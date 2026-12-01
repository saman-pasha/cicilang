/* a coroutine whose promise has none of its members: refused by the first that clang++ asks, initial_suspend (0.108; since 1.6.91), as clang refuses it -- the coroutines themselves run (test/cpp/run/co*.cpp) */
struct Task { struct promise_type { }; };
Task count() { co_return; }
int main() { return 0; }
