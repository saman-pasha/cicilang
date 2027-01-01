// GNU'S ATTRIBUTES OF A LABEL IN C++ (1.6.167; clang's ParseLabeledStatement): an `__attribute__' after a label's colon is
// the label's where a `;' follows it, and a labeled declaration's else -- `cleanup' on the declaration after `held:' runs
#include <cstdio>
static void note(int *p) { std::printf("cleanup %d\n", *p); }
static int f(int n) {
    if (n > 3) goto out;
    n += 2;
out: __attribute__((unused));
again: __attribute__((unused)) int k = n; n += k;
    if (n < 10) goto last;
    n -= 1;
last: __attribute__((unused));
    return n;
}
static int g(int n) {
    {
held: __attribute__((cleanup(note))) int k = n * 3;
        n += k;
    }
    return n;
}
int main() { std::printf("%d %d\n", f(1), f(9)); std::printf("%d\n", g(2)); return 0; }
