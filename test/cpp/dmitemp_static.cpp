struct Ag {
    int x;
    const int &c = 5;
};
int main() {
    static Ag h; return h.x;
}
