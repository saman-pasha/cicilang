template <class T> int f(T *p) {
  return (int)(p - 1 == 0);
}
int main() { int x = 1; void *v = &x; return f(v); }
