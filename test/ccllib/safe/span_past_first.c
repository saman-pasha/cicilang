/* <span.pl>: `len(first(first(s, 2), 1))' is C++'s since 1.6.214 (0.295 refused a call over a call's span); a count past the inner
   span's still stops the program, and a fixed extent's part is asked where it is read: span<int, 2> of a span<int, 3> */
#include <span.pl>
int main(void) {
    int a[3] = {1, 2, 3};
    span<int, 3> s = a;
    span<int, 2> t = s;
    return (int)len(first(first(t, 2), 1));
}
