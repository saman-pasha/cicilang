struct Ag {
    int x;
    const int &c = 5;
};
int main() {
    struct W { Ag g; int y; }; W w; return w.y;
}
