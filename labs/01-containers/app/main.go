package main

import (
	"context"
	"encoding/json"
	"fmt"
	"log/slog"
	"math/rand"
	"net/http"
	"os"
	"os/signal"
	"strconv"
	"sync/atomic"
	"syscall"
	"time"
)

var (
	startedAt = time.Now()
	requests  atomic.Uint64
	errors    atomic.Uint64
)

type config struct {
	Port        string
	Version     string
	ReadyDelay time.Duration
	FailureRate float64
}

func loadConfig() config {
	readyDelay, _ := time.ParseDuration(env("READY_DELAY", "0s"))
	failureRate, _ := strconv.ParseFloat(env("FAILURE_RATE", "0"), 64)
	return config{
		Port:        env("PORT", "8080"),
		Version:     env("APP_VERSION", "dev"),
		ReadyDelay: readyDelay,
		FailureRate: failureRate,
	}
}

func env(key, fallback string) string {
	if value := os.Getenv(key); value != "" {
		return value
	}
	return fallback
}

func routes(cfg config, logger *slog.Logger) http.Handler {
	mux := http.NewServeMux()

	mux.HandleFunc("GET /", func(w http.ResponseWriter, r *http.Request) {
		requests.Add(1)
		requestID := r.Header.Get("X-Request-ID")
		if requestID == "" {
			requestID = fmt.Sprintf("req-%d", time.Now().UnixNano())
		}
		w.Header().Set("Content-Type", "application/json")
		w.Header().Set("X-Request-ID", requestID)

		status := http.StatusOK
		if cfg.FailureRate > 0 && rand.Float64() < cfg.FailureRate {
			errors.Add(1)
			status = http.StatusInternalServerError
		}
		w.WriteHeader(status)
		_ = json.NewEncoder(w).Encode(map[string]any{
			"message":    "hello cloud native",
			"version":    cfg.Version,
			"request_id": requestID,
		})
		logger.Info("request", "method", r.Method, "path", r.URL.Path, "status", status, "request_id", requestID)
	})

	mux.HandleFunc("GET /healthz", func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusOK)
		_, _ = w.Write([]byte("ok\n"))
	})

	mux.HandleFunc("GET /readyz", func(w http.ResponseWriter, _ *http.Request) {
		if time.Since(startedAt) < cfg.ReadyDelay {
			http.Error(w, "not ready", http.StatusServiceUnavailable)
			return
		}
		w.WriteHeader(http.StatusOK)
		_, _ = w.Write([]byte("ready\n"))
	})

	mux.HandleFunc("GET /work", func(w http.ResponseWriter, r *http.Request) {
		ms, err := strconv.Atoi(r.URL.Query().Get("ms"))
		if err != nil || ms < 0 || ms > 10000 {
			http.Error(w, "ms must be between 0 and 10000", http.StatusBadRequest)
			return
		}
		select {
		case <-time.After(time.Duration(ms) * time.Millisecond):
			_, _ = fmt.Fprintf(w, "worked for %dms\n", ms)
		case <-r.Context().Done():
			return
		}
	})

	mux.HandleFunc("GET /metrics", func(w http.ResponseWriter, _ *http.Request) {
		w.Header().Set("Content-Type", "text/plain; version=0.0.4")
		_, _ = fmt.Fprintf(w, "# TYPE demo_requests_total counter\ndemo_requests_total %d\n", requests.Load())
		_, _ = fmt.Fprintf(w, "# TYPE demo_errors_total counter\ndemo_errors_total %d\n", errors.Load())
		_, _ = fmt.Fprintf(w, "# TYPE demo_uptime_seconds gauge\ndemo_uptime_seconds %.0f\n", time.Since(startedAt).Seconds())
	})

	return mux
}

func main() {
	if len(os.Args) > 1 && os.Args[1] == "healthcheck" {
		resp, err := http.Get("http://127.0.0.1:" + env("PORT", "8080") + "/healthz") // #nosec G107 -- fixed loopback target
		if err != nil {
			os.Exit(1)
		}
		defer resp.Body.Close()
		if resp.StatusCode != http.StatusOK {
			os.Exit(1)
		}
		return
	}

	cfg := loadConfig()
	logger := slog.New(slog.NewJSONHandler(os.Stdout, nil))
	server := &http.Server{
		Addr:              ":" + cfg.Port,
		Handler:           routes(cfg, logger),
		ReadHeaderTimeout: 5 * time.Second,
		ReadTimeout:       10 * time.Second,
		WriteTimeout:      15 * time.Second,
		IdleTimeout:       60 * time.Second,
	}

	go func() {
		logger.Info("server starting", "port", cfg.Port, "version", cfg.Version)
		if err := server.ListenAndServe(); err != nil && err != http.ErrServerClosed {
			logger.Error("server failed", "error", err)
			os.Exit(1)
		}
	}()

	stop := make(chan os.Signal, 1)
	signal.Notify(stop, syscall.SIGINT, syscall.SIGTERM)
	sig := <-stop
	logger.Info("shutdown signal received", "signal", sig.String())

	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	if err := server.Shutdown(ctx); err != nil {
		logger.Error("graceful shutdown failed", "error", err)
		os.Exit(1)
	}
	logger.Info("server stopped")
}
