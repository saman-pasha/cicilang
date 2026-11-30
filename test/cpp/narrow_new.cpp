int main() { int *p = new int{2.5}; int r = *p; delete p; return r; }
