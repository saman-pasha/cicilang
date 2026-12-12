int main() {
    int v = 3;
    auto f = [v] {
        auto &r = v;
        r = 5;
        return r;
    };
    return f();
}
