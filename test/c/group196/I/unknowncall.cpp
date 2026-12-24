// refused: a call of a name that nothing declares, over an instance's object that is used after it (1.6.214): the first word is
// the name's, where it was the move of v by the call
#include <cstdio>
#include <vector.pl>
int main() { vector<int> v; push_front(v, 3); printf("%zu\n", len(v)); return 0; }
