// in C++ a write in any block that returns is held to a later jump
#include <csetjmp>
#include <cstdio>
#include <cstdlib>
static std::jmp_buf env;
int main(int argc, char **) {
    char *p = static_cast<char *>(std::malloc(4));
    if (!p) return 1;
    if (setjmp(env)) { std::puts("jumped"); std::free(p); return 0; }
    if (argc > 5) { std::free(p); p = nullptr; return 1; }
    std::longjmp(env, 1);
}
