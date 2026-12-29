open Jest;
open Expect;

test("joins words", () =>
  expect(Words.join([|"hello", "world"|])) |> toEqual("hello world")
);
