template <class T> struct Pt { T *p; }; struct Node { int a; }; 
int main() { Pt<int> i;
 Pt<Node> &x = i;
 const Pt<Node> &y = i;
 Pt<Node> &&z = i;
 Pt<Node> *w = &i;
 Pt<Node> v = i; }
