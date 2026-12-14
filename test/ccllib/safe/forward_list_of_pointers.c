/* refused: a forward_list's element holds no pointer or owns what it points to (CCLLIB.md's decision 2, 1.6.142), and a
   borrow does neither */
#include <forward_list.pl>
int main(void) {
    forward_list<const char *> names;
    push_front(names, "me");
    return 0;
}
