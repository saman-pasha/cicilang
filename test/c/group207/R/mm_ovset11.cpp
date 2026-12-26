typedef decltype(nullptr) np_t;
struct Z;
void a(np_t);
void a(Z *);
int main() { a(2.5);
 a(3); }
