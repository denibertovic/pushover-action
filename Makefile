.PHONY: build-docker-image push-docker-image help

.DEFAULT_GOAL = help

export IMAGE_NAME = denibertovic/pushover-action

export DOCKER_BUILDKIT=1
export BUILDKIT_PROGRESS=plain

#export CACHE_ARGS ?= "--cache-from=${IMAGE_NAME}:latest"
export CACHE_ARGS="--no-cache"

require-%:
	@ if [ "${${*}}" = "" ]; then \
		echo "ERROR: Environment variable not set: \"$*\""; \
		exit 1; \
	fi

## Build docker image
build-docker-image: require-SHORT_SHA
	@docker buildx build ${CACHE_ARGS} \
	--load \
	-t "${IMAGE_NAME}:latest" \
	-t "${IMAGE_NAME}:sha-${SHORT_SHA}" .

## Push docker image
push-docker-image: require-SHORT_SHA
	@docker push "${IMAGE_NAME}:latest"
	@docker push "${IMAGE_NAME}:sha-${SHORT_SHA}"

## Show help screen.
help:
	@echo "Please use \`make <target>' where <target> is one of:"
	@echo
	@awk '/^[a-zA-Z\-0-9_]+:/ { \
		helpMessage = match(lastLine, /^## (.*)/); \
		if (helpMessage) { \
			helpCommand = substr($$1, 0, index($$1, ":")-1); \
			helpMessage = substr(lastLine, RSTART + 3, RLENGTH); \
			printf "%-30s %s\n", helpCommand, helpMessage; \
		} \
	} \
	{ lastLine = $$0 }' $(MAKEFILE_LIST)
