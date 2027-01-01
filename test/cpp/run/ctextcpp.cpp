// A macro file's C text in a C++ program keeps C's conversions (1.6.64): its functions give malloc's result to a typed
// pointer, and visit<show>(*v) over a const variant hands the variant's address to the text's function, as C does
#include <stdio.h>
#include <variant.pl>
#include <memory.pl>
typedef struct point { int x, y; } point;
static void show_int(int x) { printf("int %d\n", x); }
static void show_double(double x) { printf("double %g\n", x); }
static void say(const variant<int, double> *v) { visit<show>(*v); }
int main() {
    variant<int, double> a = 3;
    variant<int, double> b = 2.5;
    say(&a);
    say(&b);
    point pt = { 4, 5 };
    unique_ptr<point> u = make_unique<point>(pt);
    shared_ptr<int> s = make_shared<int>(9);
    shared_ptr<int> t = clone(&s);
    printf("%d %d %d %zu\n", get(u)->x, get(u)->y, *get(s), use_count(t));
    return 0;
}
