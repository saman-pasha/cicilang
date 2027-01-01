template <int N>
struct A {
  int ok;
  int v[N];
};
A<2> good;
A<-1> *p;
int main() {
  A<-3> bad;
  return 0;
}
