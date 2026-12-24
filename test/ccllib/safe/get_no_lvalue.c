/* the typed call by name over a call's value (0.305): the tuple is a temporary of the full expression since 1.6.214, so the
   place that get gives ends with it, and a pointer to it does not outlive the declaration */
#include <tuple.pl>
static tuple<int, int> make(void) { tuple<int, int> t = {1, 2}; return t; }
int main(void) {
    int *p = &get<0>(make());
    return *p;
}
