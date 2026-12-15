/* refused: an unordered_set of borrowed pointers names its hash and its equality, since a pointer has no hash of its own
   (1.6.153; an element that owns since 1.6.144, a borrow tied to its source since 1.6.153) */
#include <unordered_set.pl>
int main(void) {
    unordered_set<const char *> names;
    insert(names, "me");
    return 0;
}
