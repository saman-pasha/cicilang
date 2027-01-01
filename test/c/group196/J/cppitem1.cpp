int main() {
  auto c = [](int x) { return x; },
       d = [](int y) { return y; };
  return c(1) + d(2);
}

int rc_end_() { return rc_zz; }
