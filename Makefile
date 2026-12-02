.PHONY: all pull update dev clean

all: dev

pull:
	@printf "\033[1;34m==>\033[0m Pulling...\n"
	@git pull


update: pull
	@printf "\033[1;34m==>\033[0m Building...\n"
	@npm run merodi hook update


dev: build
	@printf "\033[1;34m==>\033[0m Starting development server...\n"
	@npm install
	@npm run dev

clean:
	@printf "\033[1;34m==>\033[0m Cleaning...\n"
	@npm run clean
