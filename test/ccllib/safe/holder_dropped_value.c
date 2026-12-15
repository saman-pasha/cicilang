/* refused: a struct of no tag that a typedef names, which holds an instance, made by a call and given no name -- nothing
   drops it (1.6.145): the check finds its drop by its C name, __ccl_drop_typedef_box */
#include <string.pl>
typedef struct { string label; int k; } box;
static box make(int k) { box b; b.label = "box-of-the-long-name"; b.k = k; return b; }
int main(void) {
    make(1);
    return 0;
}
