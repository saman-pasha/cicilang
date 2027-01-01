template <class T>
struct Inc {
  int a;
  typename T::type x;
};
struct H { Inc<long> *n; };
int main() {
  H h; h.n = nullptr;
  return h.n->a;
}
