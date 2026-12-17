// An exception out of a noexcept function calls std::terminate through clang++'s `__clang_call_terminate', a linkonce_odr
// hidden helper of the unit (1.6.165; the driver gate holds its IR to clang++'s): the handler that std::set_terminate names
// runs, and the program ends there
#include <cstdio>
#include <exception>
#include <cstdlib>
void thrower(int x) { if (x > 0) throw x; }
int guarded(int x) noexcept { thrower(x); return x + 1; }
struct Box { int v; ~Box() noexcept { std::printf("drop %d\n", v); } };
int boxed(int x) noexcept { Box b{x}; thrower(x); return b.v; }
void onterm() { std::puts("terminate"); std::fflush(stdout); std::exit(0); }
int main(int argc, char **) {
    std::set_terminate(onterm);
    std::printf("%d %d\n", guarded(0), boxed(0));
    std::fflush(stdout);
    return guarded(argc);
}
