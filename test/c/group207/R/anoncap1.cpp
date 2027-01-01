// A BLOCK'S ANONYMOUS UNION'S MEMBERS IN A LAMBDA AND ITS CAPTURE LIST (1.6.219)
int main() {
    union { int i; unsigned char b[4]; };
    i = 5; int q = 2;
    auto f = [=] { return i + 1; };
    auto g = [&] { return i + b[1] + q; };
    auto h = [&i] { return i + 1; };
    auto h2 = [i, b] { return i + b[0]; };
    auto h3 = [i = i] { return i; };
    auto h4 = [q] { return i; };
    auto h5 = [] { return i; };
    auto h6 = [] { return sizeof(i); };
    auto h7 = [&q, &i] { i = 3; return q; };
    auto h8 = [=, &i] { i = 3; return q; };
    auto h9 = [&] { auto in = [&] { return i; }; return in(); };
    return f() + g();
}
