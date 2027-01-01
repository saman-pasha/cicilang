int f(int (&ar)[2]) { int n = 0; for (const auto c : ar) { c++; n += c; } return n; }
