int main() {
#line 70 "orig.cpp"
  auto f = [](int a) { return a; }; int *p = f;
  int g = [] { return 1; };
  f("s"); auto h = [](auto x) { return x; }; 
  return 0; }
