// A vector of a struct that a for declares, dropped by hand at the end of each pass and pushed to again in the next
// (1.6.19): the drop freed its buffer, and the next pass pushed into it -- refused in the second pass, which the check
// walks since 1.6.19; since 1.6.137 the struct's own drop drops the vector where the loop ends, and the hand drop is
// refused where it stands
#include <vector.pl>
typedef struct holder { vector<int> items; int n; } holder;
int main(void) {
    int t = 0;
    for (holder h; t < 3; t++) { push_back(h.items, t); t += (int)len(h.items); vector_int_drop(&h.items); }
    return t;
}
