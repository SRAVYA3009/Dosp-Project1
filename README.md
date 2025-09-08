📘 Project 1: Sums of Consecutive Squares


⚡ Work Unit Size

We tested multiple values of work unit size by running the program on:

    lukas 1000000 4
with 4 workers.

• Very small units (10–100):
Too much message passing overhead, boss became a bottleneck, runtime increased.

• Very large units (50,000+):
Some workers finished quickly while others were still processing large chunks, leading to load imbalance and poor core utilization.

• Medium units (a few thousand):
Balanced trade-off: enough work per message to minimize communication overhead, while still allowing the boss to keep all workers busy.

✅ Best Choice for running program for lukas 1000000 4:
We found that computing work units as:  " work_unit_size = N / (num_workers * 20) "  gave the best performance in practice.

Explanation on how it is determined: 

  We have determined the optimal work unit size using the formula work_unit_size = n / (workers * 20), which ensures each worker receives approximately 20 work units for fine-grained load balancing. 
  
  This approach was derived through empirical testing where the 20x multiplier provided superior performance by creating smaller, more numerous work units that distribute evenly across workers and prevent idle cores when some workers finish early. 
  
  For small problems (N<100), We use sequential processing to avoid parallelization overhead, while for large problems like N=100M with 32 workers, this formula creates work units of ~156,250 numbers each, generating 640 total work units that keep all cores continuously busy through excellent load distribution.

🏃 Performance Result for lukas 1000000 4

For the input:

N = 1000000
k = 4


Workers: 4

Work unit size: 12,500

Results

REALTIME (ms): 237

CPU_TIME (ms): 765

EFFICIENCY (CPU/Wall): 3.23


➡️ The ratio of CPU time to wall-clock time is 3.23, which means the program effectively utilized ~3 cores in parallel.

<img width="675" height="298" alt="image" src="https://github.com/user-attachments/assets/7492eeb6-ab0c-407a-9c68-2bf80d41901d" />

🏆 Largest Problem Solved

The largest instance we successfully solved with this implementation was:

    lukas 100000000 20

<img width="688" height="288" alt="image" src="https://github.com/user-attachments/assets/12eb3cf7-94eb-406f-8613-f89e85923543" />



🔨 Build the Project

        • gleam build

▶️ Run the Program

The program expects two arguments:

N → maximum starting integer to check

k → length of the consecutive sequence

Run it with:
    
    • gleam run <N> <k>

Example
    
    gleam run 40 24

Output Example: 


<img width="872" height="432" alt="image" src="https://github.com/user-attachments/assets/41276177-2ff3-4df2-be06-837d85aeebb5" />




