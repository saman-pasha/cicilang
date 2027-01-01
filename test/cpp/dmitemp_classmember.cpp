struct Ag {
    int x;
    const int &c = 5;
};
struct W {
    Ag g;
    int y = 1;
};
int main() {
    W w;
    return w.y;
}
