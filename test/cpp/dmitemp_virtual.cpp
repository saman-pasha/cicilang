struct V {
    const int &c = 5;
    virtual void f() {}
};
int main() {
    V v;
    return v.c - 5;
}
