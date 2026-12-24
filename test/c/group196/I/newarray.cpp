// refused: an array of objects that own is no new-expression's (1.6.214)
#include <vector.pl>
int main() { own vector<int> *p = new vector<int>[3]; delete[] p; return 0; }
