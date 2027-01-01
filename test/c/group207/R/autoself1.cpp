// AN AUTO VARIABLE NAMED IN ITS OWN INITIALIZER, EACH FORM (1.6.219)
int g1() { auto s = sizeof(s); return 1; }
int g2() { auto s = 1 + sizeof(s); return 1; }
int g3() { auto t = [](int x) { return x; }; auto s = sizeof(s); return 1; }
int g4() { int s = sizeof(s); return s; }
int g5() { auto s = s; return 1; }
int g6() { auto s = 3 + s; return 1; }
int g7() { auto y = 3; auto s = &s; return y; }
int g8() { const auto s = sizeof s; return 1; }
int g9() { auto &s = s; return 1; }
int main() { return 0; }
