/* A STREAM WRITES A STRING, A VIEW, A BITSET AND A POINTER'S INSTANCE (1.6.130): a vector has no form of `<<', as C++'s
   has none, and is refused by name */
#include <vector.pl>
#include <iostream.pl>
int main(void) {
    vector<int> v;
    push_back(v, 1);
    cout << v;
    return 0;
}
