import gleam/dict
import gleam/dynamic
import rasa/table

pub fn insert_test() {
  let t = table.new() |> table.build

  let assert Ok(Nil) = table.insert(t, "key", 10)
}

pub fn insert_new_test() {
  let t = table.new() |> table.build

  let assert Ok(Nil) = table.insert_new(t, "key", 10)
}

pub fn insert_new_error_test() {
  let t = table.new() |> table.build

  let assert Ok(Nil) = table.insert_new(t, "key", 10)
  let assert Error(Nil) = table.insert_new(t, "key", 20)
}

pub fn lookup_test() {
  let t = table.new() |> table.build

  let assert Ok(_) = table.insert(t, "key", 10)

  let assert Ok(10) = table.lookup(t, "key")
}

pub fn member_test() {
  let t = table.new() |> table.build

  let assert Ok(False) = table.member(t, "key")

  let assert Ok(Nil) = table.insert(t, "key", 10)

  let assert Ok(True) = table.member(t, "key")
}

pub fn member_after_drop_test() {
  let t = table.new() |> table.build

  let assert Ok(Nil) = table.insert(t, "key", 10)
  let assert Ok(Nil) = table.drop(t)

  let assert Error(Nil) = table.member(t, "key")
}

pub fn delete_test() {
  let t = table.new() |> table.build

  let assert Ok(_) = table.insert(t, "key", 10)
  let assert Ok(10) = table.lookup(t, "key")
  let assert Ok(Nil) = table.delete(t, "key")
  let assert Error(Nil) = table.lookup(t, "key")
}

pub fn delete_if_value_test() {
  let t =
    table.new()
    |> table.with_kind(table.OrderedSet)
    |> table.with_access(table.Public)
    |> table.build

  let value = #(10, ["value"])
  let assert Ok(Nil) = table.insert(t, "key", value)
  let assert Ok(Nil) = table.insert(t, "other", value)

  let assert Ok(False) = table.delete_if_value(t, "key", #(20, ["value"]))
  let assert Ok(found) = table.lookup(t, "key")
  assert found == value

  let assert Ok(True) = table.delete_if_value(t, "key", value)
  let assert Ok(False) = table.member(t, "key")
  let assert Ok(True) = table.member(t, "other")
  let assert Ok(False) = table.delete_if_value(t, "key", value)
}

pub fn delete_if_value_after_drop_test() {
  let t = table.new() |> table.build

  let assert Ok(Nil) = table.insert(t, "key", 10)
  let assert Ok(True) = table.delete_if_value(t, "key", 10)
  let assert Ok(Nil) = table.drop(t)
  let assert Error(Nil) = table.delete_if_value(t, "key", 10)
}

pub fn delete_if_value_ordered_set_key_alias_test() {
  let t = table.new() |> table.with_kind(table.OrderedSet) |> table.build
  let key = #("key", dynamic.int(1))
  let alias = #("key", dynamic.float(1.0))

  let assert Ok(Nil) = table.insert(t, key, dynamic.int(10))
  let assert Ok(False) = table.delete_if_value(t, alias, dynamic.float(10.0))
  let assert Ok(True) = table.delete_if_value(t, alias, dynamic.int(10))
  let assert Ok(False) = table.member(t, key)
}

pub fn delete_if_value_map_key_test() {
  let t = table.new() |> table.build
  let key = dict.from_list([#("a", 1)])
  let other = dict.insert(key, "b", 2)

  let assert Ok(Nil) = table.insert(t, key, 10)
  let assert Ok(Nil) = table.insert(t, other, 10)
  let assert Ok(True) = table.delete_if_value(t, key, 10)
  let assert Ok(False) = table.member(t, key)
  let assert Ok(True) = table.member(t, other)
}

pub fn drop_test() {
  let t = table.new() |> table.build

  let assert Ok(_) = table.insert(t, "key", 10)
  let assert Ok(10) = table.lookup(t, "key")
  let assert Ok(Nil) = table.drop(t)
  let assert Error(Nil) = table.lookup(t, "key")
}

pub fn first_test() {
  let t =
    table.new()
    |> table.with_kind(table.OrderedSet)
    |> table.build

  let assert Ok(Nil) = table.insert(t, "a", 10)
  let assert Ok(Nil) = table.insert(t, "b", 20)

  let assert Ok(#("a", 10)) = table.first(t)
}

pub fn first_empty_test() {
  let t = table.new() |> table.build

  let assert Error(Nil) = table.first(t)
}

pub fn delete_first_test() {
  let t =
    table.new()
    |> table.with_kind(table.OrderedSet)
    |> table.build

  let assert Ok(Nil) = table.insert(t, "a", 10)
  let assert Ok(Nil) = table.insert(t, "b", 20)

  let assert Ok(#("a", 10)) = table.delete_first(t)
  let assert Ok(#("b", 20)) = table.first(t)
}

pub fn delete_first_empty_test() {
  let t = table.new() |> table.build

  let assert Error(Nil) = table.delete_first(t)
}

pub fn delete_last_test() {
  let t =
    table.new()
    |> table.with_kind(table.OrderedSet)
    |> table.build

  let assert Ok(Nil) = table.insert(t, "a", 10)
  let assert Ok(Nil) = table.insert(t, "b", 20)

  let assert Ok(#("b", 20)) = table.delete_last(t)
  let assert Ok(#("a", 10)) = table.last(t)
}

pub fn delete_last_empty_test() {
  let t = table.new() |> table.build

  let assert Error(Nil) = table.delete_last(t)
}

pub fn last_test() {
  let t =
    table.new()
    |> table.with_kind(table.OrderedSet)
    |> table.build

  let assert Ok(Nil) = table.insert(t, "a", 10)
  let assert Ok(Nil) = table.insert(t, "b", 20)

  let assert Ok(#("b", 20)) = table.last(t)
}

pub fn last_empty_test() {
  let t = table.new() |> table.build

  let assert Error(Nil) = table.last(t)
}

pub fn to_list_test() {
  let t =
    table.new()
    |> table.with_kind(table.OrderedSet)
    |> table.build

  let assert Ok([]) = table.to_list(t)

  let assert Ok(Nil) = table.insert(t, "a", 10)

  let assert Ok([#("a", 10)]) = table.to_list(t)

  let assert Ok(Nil) = table.insert(t, "b", 20)

  let assert Ok([#("a", 10), #("b", 20)]) = table.to_list(t)
}

pub fn is_empty_test() {
  let t = table.new() |> table.build

  let assert True = table.is_empty(t)

  let assert Ok(Nil) = table.insert(t, "a", 10)

  let assert False = table.is_empty(t)

  let assert Ok(Nil) = table.delete(t, "a")

  let assert True = table.is_empty(t)
}

pub fn dropped_table_is_empty_test() {
  let t = table.new() |> table.build

  let assert True = table.is_empty(t)

  let assert Ok(Nil) = table.drop(t)

  let assert True = table.is_empty(t)
}

pub fn size_test() {
  let t = table.new() |> table.build

  let assert Ok(0) = table.size(t)

  let assert Ok(Nil) = table.insert(t, "a", 10)

  let assert Ok(1) = table.size(t)

  let assert Ok(Nil) = table.insert(t, "b", 10)

  let assert Ok(2) = table.size(t)
}

pub fn private_test() {
  let t =
    table.new()
    |> table.with_access(table.Private)
    |> table.build

  let assert Ok(table.Private) = table.access(t)
}

pub fn protected_test() {
  let t =
    table.new()
    |> table.with_access(table.Protected)
    |> table.build

  let assert Ok(table.Protected) = table.access(t)
}

pub fn public_test() {
  let t =
    table.new()
    |> table.with_access(table.Public)
    |> table.build

  let assert Ok(table.Public) = table.access(t)
}

pub fn set_test() {
  let t =
    table.new()
    |> table.with_kind(table.Set)
    |> table.build

  let assert Ok(table.Set) = table.kind(t)
}

pub fn ordered_set_test() {
  let t =
    table.new()
    |> table.with_kind(table.OrderedSet)
    |> table.build

  let assert Ok(table.OrderedSet) = table.kind(t)
}

pub fn insert_overwrite_test() {
  let t = table.new() |> table.build

  let assert Ok(Nil) = table.insert(t, "key", 10)
  let assert Ok(10) = table.lookup(t, "key")

  let assert Ok(Nil) = table.insert(t, "key", 20)
  let assert Ok(20) = table.lookup(t, "key")

  let assert Ok(1) = table.size(t)
}

pub fn insert_after_drop_test() {
  let t = table.new() |> table.build

  let assert Ok(Nil) = table.drop(t)
  let assert Error(Nil) = table.insert(t, "key", 10)
}

pub fn lookup_after_drop_test() {
  let t = table.new() |> table.build

  let assert Ok(Nil) = table.insert(t, "key", 10)
  let assert Ok(Nil) = table.drop(t)
  let assert Error(Nil) = table.lookup(t, "key")
}

pub fn size_after_drop_test() {
  let t = table.new() |> table.build

  let assert Ok(Nil) = table.insert(t, "key", 10)
  let assert Ok(Nil) = table.drop(t)
  let assert Error(Nil) = table.size(t)
}

pub fn delete_after_drop_test() {
  let t = table.new() |> table.build

  let assert Ok(Nil) = table.insert(t, "key", 10)
  let assert Ok(Nil) = table.drop(t)
  let assert Error(Nil) = table.delete(t, "key")
}

pub fn drop_after_drop_test() {
  let t = table.new() |> table.build

  let assert Ok(Nil) = table.drop(t)
  let assert Error(Nil) = table.drop(t)
}

pub fn delete_missing_key_test() {
  let t = table.new() |> table.build

  let assert Ok(Nil) = table.delete(t, "nonexistent")
}
