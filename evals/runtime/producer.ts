const candidate: number = 3;
const increment: number = (255 + 1) % 256;
const a: number = 1e16, b: number = -1e16, c: number = 1;
const input: number[] = [4294967296, 1];
const converted: number[] = input.map((x: number) => x | 0);
console.log(JSON.stringify({candidate, increment,
  reassociated: [(a + b) + c, a + (b + c)], converted}));
