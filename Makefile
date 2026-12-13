.DEFAULT_GOAL := help
.NOTPARALLEL:
.PHONY: help fetch card sim fpga verify all
help:
	@echo 'make fetch | card | sim | fpga | verify | all'
	@echo 'all builds from a fresh checkout. No device is programmed.'
fetch:
	bash scripts/fetch.sh
card:
	python3 scripts/disks.py
sim:
	bash scripts/sim.sh
fpga:
	bash scripts/build.sh
verify:
	python3 scripts/payload.py
all: fetch card sim fpga verify
