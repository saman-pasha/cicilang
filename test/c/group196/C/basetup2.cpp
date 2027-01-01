template <int I, class T> struct Leaf { T v; }; struct TB : Leaf<0, int>, Leaf<1, double> {}; struct Tup : TB {}; struct One : Leaf<3, char> {};
template <int I, class T> int id(Leaf<I, T> &) { return I; } template <class T, int I> T &byt(Leaf<I, T> &l) { return l.v; }
int main() { Tup t; One o; id(o); byt<double>(t) = 1; byt<int>(t) = 2; id(t); byt<char>(t) = 1; id<4>(o); }
