/* refused: a forward_list has no push at its back, no back and no prev -- a node names the next one alone (0.278; push
   until 1.6.138) */
#include <forward_list.pl>
int main(void) {
    forward_list<int> l;
    push(l, 1);
    return 0;
}
