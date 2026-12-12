int gi;
struct S {
    int f(double &r = gi);
    static int g(int &&r = gi) { return r; }
};
int main() { return 0; }
