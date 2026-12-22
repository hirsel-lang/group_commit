# Benchmark

The time to replace the code of every owner once: grouped through the coordinator, and one owner
at a time with `IndependentOwner`. Both validate the candidate and migrate the state under the same
limits. Grouped rounds also vote, observe the decision, release and reclaim the old code. A round
runs in one unit with no calls in flight, so this is the cost of the protocol and not of waiting.

The dependency path expects this directory and the library as sibling members of one workspace:

```sh
mkdir WS && cp -r CHECKOUT WS/group_commit && mv WS/group_commit/bench WS/bench
echo 'pkg_v1.Workspace(members: ["group_commit", "bench"])' > WS/hirsel.hdata
cd WS && hirsel lock . && hirsel build bench --release -o run && ./run
```

Nanoseconds per owner, the fastest of three runs of nine batches of 500 rounds. Hirsel `7bc19403b4`,
release build, one pinned core of an Intel i9-13900 that other jobs were also using.

| Owners | Grouped | Alone |
|---:|---:|---:|
| 1 | 4,325 | 1,044 |
| 2 | 6,603 | 1,057 |
| 8 | 4,511 | 1,712 |
| 32 | 6,242 | 2,337 |
