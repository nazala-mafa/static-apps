# Modul yang perlu di-build (lp-kopi-test & tutorial-pos-bengkel sudah statis)
BUILD_MODULES := gim-sihir sistemaku fxvera lp-creative-agency
NODE_IMAGE    := node:22

.DEFAULT_GOAL := help
.PHONY: help install update pull build up down logs

help:
	@echo "make install  - setup pertama: submodule, build, jalankan"
	@echo "make update   - tarik perubahan, build ulang yang berubah"
	@echo "make logs     - lihat log container"
	@echo "make down     - matikan"

.env:
	cp .env.example .env

install: .env
	@net=$$(sed -n 's/^TRAEFIK_NETWORK=//p' .env); net=$${net:-traefik}; \
	docker network inspect $$net >/dev/null 2>&1 || docker network create $$net
	$(MAKE) update

# flock: cegah dua update berjalan bersamaan
update:
	@mkdir -p .state
	@flock -n .state/lock $(MAKE) --no-print-directory pull build up

pull:
	@if git rev-parse --abbrev-ref '@{u}' >/dev/null 2>&1; then git pull --ff-only --no-recurse-submodules; fi
	git submodule sync --quiet
	git submodule update --init --remote

# Build hanya jika commit modul berbeda dari build sukses terakhir
build:
	@mkdir -p .state
	@set -e; for m in $(BUILD_MODULES); do \
		rev=$$(git -C html/$$m rev-parse HEAD); \
		if [ "$$rev" != "$$(cat .state/$$m 2>/dev/null)" ]; then \
			echo ">> build $$m"; \
			docker run --rm --user $$(id -u):$$(id -g) -e HOME=/tmp \
				-v "$(CURDIR)/html/$$m:/app" -w /app $(NODE_IMAGE) \
				sh -c "npm ci && npm run build"; \
			echo $$rev > .state/$$m; \
		fi; \
	done

# Restart nginx hanya bila ada build baru, commit modul baru, atau config berubah
up:
	docker compose up -d
	@new=$$( { cat .env nginx/conf.d/* $(addprefix .state/,$(BUILD_MODULES)); git submodule status; } | sha1sum ); \
	if [ "$$new" != "$$(cat .state/up 2>/dev/null)" ]; then \
		docker compose restart nginx && echo "$$new" > .state/up; \
	fi

down:
	docker compose down

logs:
	docker compose logs -f --tail=100
