Hints:

- Day 4, part 2: Perused r/adventofcode for hints, found [this post](https://www.reddit.com/r/adventofcode/comments/1ye2c7h/2026_day_4_c_an_interesting_efficient_solution/).
  - I used the $O(n^2)$ solution described at the top of the post; didn't dig into the FFT stuff.
  - This basically gave me the full algorithm to solve the problem, didn't really give me _just_ a hint.
- Day 6, part 2:
  - Saw [this post](https://www.reddit.com/r/adventofcode/s/ZvCBeWVXfq) on r/adventofcode. Saw "trilateration manhattan distance" mentioned, something for me to look into.
- Day 8, part 2:
  - https://www.reddit.com/r/adventofcode/s/KjY5aPNhSw
  - Comments on https://www.reddit.com/r/adventofcode/s/HQjgeyVJJa:
    - https://www.reddit.com/r/adventofcode/s/xcJvvoi3eg
    - https://www.reddit.com/r/adventofcode/s/vyMRpKms7M
  - Spoke with a friend about the problem. I then understood how triangular numbers mattered, plus the idea of working backward from an index to how the char got there.
- Day 10, part 2:
  - While doing general algorithm research, I was headed toward trying A\* for this. I then saw [this post](https://www.reddit.com/r/adventofcode/s/UQMvmQVpn6) which recommended using part 1 shortest paths as the heuristic.
  - Got a hint from a friend: A* heuristic should not be the sum of the bots' distance from goal (which was what I was doing).
  - After fumbling my way to the correct answer (my A* algorithm was giving me an answer that was too high, but I was able to manually modify it given info from my previous BFS attempt to shoehorn out of it the right answer), used AI tools to find the bug in my code.
- Day 11, part 2:
  - Talking with friends, got the idea to work through the program backwards.
