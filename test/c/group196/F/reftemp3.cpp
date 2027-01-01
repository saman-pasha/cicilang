struct M { const int &r = 1; };
struct H { M m; int z; };
int main() { H h; return 0; }
