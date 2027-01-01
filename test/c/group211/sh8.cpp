extern const int c2; int t = 9;
int main() { enum { t = 5, u = t + c2 }; return u; }
const int c2 = 3;
