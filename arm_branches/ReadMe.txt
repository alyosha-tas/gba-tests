Follow on tests to png183's tests. 

When a Bx occurs that switches to Thumb mode occurs that doesn't clear the pipeline, the next instruction executes as normal in ARM mode. The instruction after that was fetched in ARM mode (so is 32 bits) but will execute in Thumb mode. The lower 2 bytes are executed as thumb instruction. The upper 2 bytes are never executed. The fetch that is done while the last ARM instruction is executing is done as a 16 bit thumb instruction, which effects timing.

Since thumb mode has some instructions that can access the high registers, another side effect of not clearing the pipeline is that the LDM^ glitch effects those thumb mode instructions too.

TODO: prefetcher effects, IRQs.
