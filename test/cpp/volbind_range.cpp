int main() { int arr[2][2] = {{1, 2}, {3, 4}}; int t = 0;
  for (volatile auto [a, b] : arr) t += a + b;
  return t; }
