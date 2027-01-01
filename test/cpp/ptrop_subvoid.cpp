int main() {
  int a = 1; void *p = &a, *q = &a;
  return (int)(p - q);
}
