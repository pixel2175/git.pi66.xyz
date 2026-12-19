.PHONY: all init install build watch release update pull clean test

all: release

init:
	@npm install

build: init
	@npm run build

watch: init
	@npm run dev

release: init
	@npm run release

install: release
	@rm -rf public && mv public-draft public

clean:
	@npm run clean

test:
	@bash tests/run.sh
