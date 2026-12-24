/* refused: a borrow out of a struct of no tag that holds an instance, made by a call and given no name: the end of the
   declaration drops it, by its drop's C name, __ccl_drop_typedef_box (1.6.145). `make(1);', which was refused here, is dropped
   at its statement's end since 1.6.214 */
#include <string.pl>
typedef struct { string label; int k; } box;
static box make(int k) { box b; b.label = "box-of-the-long-name"; b.k = k; return b; }
int main(void) {
    const char *p = c_str(make(1).label);
    return *p;
}
