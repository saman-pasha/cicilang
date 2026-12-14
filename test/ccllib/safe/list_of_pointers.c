/* refused: a list's element holds no pointer or owns what it points to (CCLLIB.md's decision 2, 1.6.142), and a borrow does neither */
#include <list.pl>
int main(void) {
    list<const char *> names;
    push(names, "me");
    return 0;
}
