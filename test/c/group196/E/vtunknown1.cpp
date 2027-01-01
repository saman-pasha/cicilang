template <class T> nosuch Small = sizeof(T) <= 4;
int main() {
  Small auto x = 1.5;
  return (int)x;
}
