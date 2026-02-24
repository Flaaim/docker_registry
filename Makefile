init: docker-down-clear docker-pull docker-build docker-up
up: docker-up
down: docker-down

docker-up:
	docker-compose up -d

docker-down:
	docker-compose down --remove-orphans

docker-down-clear:
	docker-compose down -v --remove-orphans

docker-pull:
	docker-compose pull

docker-build:
	docker-compose build

ifneq ("$(wildcard .env.production)","")
    include .env.production
    export
endif

deploy:
	ssh ${HOST} -p ${PORT} 'rm -rf registry && mkdir registry'

	scp -P ${PORT} docker-compose-production.yml ${HOST}:registry/docker-compose.yml
	scp -P ${PORT} -r docker ${HOST}:registry/docker
	scp -P ${PORT} ${HTPASSWD_FILE} ${HOST}:registry/htpasswd

	envsubst < .env.template > .env.local
	scp -P ${PORT} .env.local ${HOST}:registry/.env
	rm .env.local

	ssh ${HOST} -p ${PORT} 'cd registry && docker compose pull'
	ssh ${HOST} -p ${PORT} 'cd registry && docker compose up --build --remove-orphans -d'
