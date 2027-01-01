template <class T> struct Pt { T *p; }; struct Q { int b; };
int main() { Pt<int> i;
 Q &x = i;
 const Q &y = i; }
