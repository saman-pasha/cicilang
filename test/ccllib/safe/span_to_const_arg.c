/* <span.pl>: a span of const int handed where a span of int is taken, whose elements the function may write, as C++ refuses
   it (0.295); a span of int goes where a span of const int is taken since 1.6.214 */
#include <span.pl>
static void clear(span<int> s) { s[0] = 0; }
int main(void) {
    int a[3] = {1, 2, 3};
    span<const int> s = a;
    clear(s);
    return a[0];
}
