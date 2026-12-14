/* refused: a deque's element holds no pointer or owns what it points to (CCLLIB.md's decision 2, 1.6.141), and a borrow does neither */
#include <deque.pl>
int main(void) {
    deque<const char *> names;
    push(names, "me");
    return 0;
}
