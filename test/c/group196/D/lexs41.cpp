struct P { int a, b; };
int h(P);
int main() {
  return h({ { 1 2 }, 3 });
}
