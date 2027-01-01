template <class T> struct B { const T c; };
int main() { B<int> b = B<int>(); (void)b; return 0; }
