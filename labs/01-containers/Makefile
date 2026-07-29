SHELL := /bin/bash
IMAGE ?= cloud-native-demo:v1
NAME ?= cloud-native-demo

.PHONY: test image run stop logs smoke inspect

test:
	cd app && go test ./...

image:
	docker build -t $(IMAGE) .

run: stop
	docker run -d --name $(NAME) -p 8080:8080 \
	  --read-only --tmpfs /tmp --cap-drop ALL --security-opt no-new-privileges \
	  --memory 128m --cpus 0.5 -e APP_VERSION=container-v1 $(IMAGE)

stop:
	-docker rm -f $(NAME) >/dev/null 2>&1

logs:
	docker logs $(NAME)

smoke:
	./tests/smoke.sh

inspect:
	docker inspect $(NAME)
