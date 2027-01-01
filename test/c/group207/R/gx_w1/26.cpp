template <class T> struct Pt { T *p; }; struct Q { int b; };
int main() { Q i;
 Pt<int> &x = i;
 const Pt<int> &y = i; }
