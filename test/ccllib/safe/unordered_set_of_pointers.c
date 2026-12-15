/* refused: an unordered_set's element holds no pointer, or owns what it points to (CCLLIB.md's decision 2; a key that
   owns since 1.6.144) */
#include <unordered_set.pl>
int main(void) {
    unordered_set<const char *> names;
    insert(names, "me");
    return 0;
}
