/* refused: a second object that the call writes, given a value (1.6.214): a temporary is the call's object or a const argument */
#include <vector.pl>
static vector<int> mk(void) { return [1]; }
int main(void) { vector<int> v; swap(v, mk()); return (int)len(v); }
