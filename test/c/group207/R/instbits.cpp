// ... and a bit-field is, whatever stands beside it.
template <class T> struct B { T b : 3; [[no_unique_address]] T e; }; struct E {};
int main() { B<int> i; B<float> f; B<E> e; return 0; }
