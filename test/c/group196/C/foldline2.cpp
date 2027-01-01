// 1.6.214: an empty fold at its own line in the body, with what asked the instance
template <class... T> int all(T... t) {
  int k = 0;
  k += (t + ...);
  return k;
}
int main() {
  return all();
}
