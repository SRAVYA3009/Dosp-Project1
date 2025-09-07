Hello this is the readme file of this project:

 • The size of the work unit: 


 We tested multiple values of work unit size by running the program on lukas 1000000 4 with 8 workers.

• Very small units (e.g., 10–100):
Too much message passing overhead, boss became a bottleneck, runtime increased.

• Very large units (e.g., 50,000+):
Some workers finished quickly while others were still processing large chunks, leading to load imbalance and poor core utilization.

• Medium units (a few thousand):
Balanced trade-off: enough work per message to minimize communication overhead, while still allowing the boss to keep all workers busy.

• Best Choice:
We found that computing work units as:  "work_unit_size =  𝑁/(num_workers * 20)" gave the best performance in practice.





• The result of running your program for lukas 1000000 4




