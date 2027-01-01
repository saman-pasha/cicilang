struct Y { int &r; };
int main() {
  Y *p = new Y{};
  delete p;
  return 0;
}
