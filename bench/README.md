# Benchmark

The cost of replacing the code of every owner once: `grouped` through the coordinator, and
`alone` with `IndependentOwner`, the floor. Both validate the candidate and migrate the state under
the same limits. Grouped rounds also vote, observe the decision, release and reclaim the old code. A
round runs in one unit with no calls in flight, so this is the cost of the protocol and not of
waiting. Nothing here reaches a disk.

The dependency path expects this directory and the library as sibling members of one workspace:

```sh
mkdir WS && cp -r CHECKOUT WS/group_commit && mv WS/group_commit/bench WS/bench
echo 'pkg_v1.Workspace(members: ["group_commit", "bench"])' > WS/hirsel.hdata
cd WS && hirsel lock . && hirsel build bench --release -o run && ./run grouped 8 2000
```

The arguments are the row, the owners and the rounds.

Per owner, Hirsel `73ec8ff05f`, release build, one pinned performance core of an Intel i9-13900
that other jobs were also using. Instructions are the difference between a run and one of twice the
rounds. Times are medians of 15 alternating pairs. The ratio is the median of the pairs, with the
4th and 12th of the 15 beside it.

| Owners | Alone, instructions | Grouped, instructions | Alone, ns | Grouped, ns | Time ratio |
|---:|---:|---:|---:|---:|---:|
| 1 | 16,278 | 60,357 | 2,877 | 9,523 | 3.28 (2.80 to 3.85) |
| 8 | 16,209 | 36,149 | 3,068 | 5,986 | 1.86 (1.81 to 2.03) |
| 32 | 16,197 | 33,712 | 3,404 | 6,195 | 1.80 (1.57 to 2.05) |
