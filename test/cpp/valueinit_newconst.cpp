struct P { const int c; int d; };
int main() {
  P *p = new P();
  int d = p->d;
  delete p;
  return d;
}
