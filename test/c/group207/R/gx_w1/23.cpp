template <class T> struct Pt { T *p; }; struct Node { int a; };
int main() { Pt<int> i;
 Pt<Node> &&z = i; }
