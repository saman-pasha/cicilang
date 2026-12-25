// the read's errors of a function's lines stand before the lowering's of a case label
constexpr int z = 0, k = 5;
int main() {
  enum H { h1 = k % z };
  enum I { h2 = k % z };
  switch (k) { case k / z: break; }
  switch (k) { case 1: break; case k % z: break; }
  enum J { h3 = k % z };
  return 0;
}
