struct Ag {
    int x;
    const int &c = 5;
};
int main() {
    Ag h; return h.x;
}
