## Makefile Instructions

1. Open the directory with gitbash
2. Run `echo 'export PATH="$PATH:C:\AMDDesignTools\{version}\Vivado\bin"` >> ~/.bashrc` or `echo 'export PATH="$PATH:"C:\Xilinx\2026.1\Vivado\bin" >> ~/.bashrc`, check your path.
3. Run `make regress`
	1. You can change the amount of cores it runs on with `make regress -j{num_cores}`
