.PHONY: setup simulator

setup:
	@/bin/sh scripts/setup.sh

simulator: setup
	@java_home=$$(/usr/libexec/java_home -F -v 21) && \
		PATH="$$java_home/bin:$$PATH" ./nand2tetris/tools/HardwareSimulator.sh
