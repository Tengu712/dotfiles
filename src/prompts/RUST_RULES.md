---
name: rust-rules
description: Coding style that must always be applied when writing or editing Rust code (*.rs, Cargo.toml).
paths:
  - "**/*.rs"
  - "**/Cargo.toml"
---

# Rust Rules

These rules must always be applied when writing Rust code.

## Use shadowing

Name variables based on "what they are" rather than their type.
On that basis, you do not need to avoid giving them the same name at all.
Shadowing also helps prevent later code from accidentally referring to a stale value.

```rs
// Bad Example
let renderer_result = pollster::block_on(Renderer::new(
    Box::new(event_loop.owned_display_handle()),
    window.clone(),
));
let renderer = match renderer_result {
  // ...
};

// Good Example
let renderer = pollster::block_on(Renderer::new(
    Box::new(event_loop.owned_display_handle()),
    window.clone(),
));
let renderer = match renderer {
  // ...
};
```

## Use `v` or `e` for short-lived bindings in pattern matching

Use `v` for a successful value and `e` for an error.
Here, "pattern matching" refers to every variable binding that does not explicitly use `let` (e.g. `if let`, closure arguments).

```rs
// Bad Example
match object.get_image() {
    Ok(texture) => self.cache(texture),
    Err(error) => eprintln!("{error}"),
}

// Good Example
match object.get_image() {
    Ok(v) => self.cache(v),
    Err(e) => eprintln!("{e}"),
}
```

## Start function and method names with a verb

```rs
// Bad Example
fn save_directory() -> PathBuf {
    // Get the path of the directory where save data is stored
}

// Good Example
fn get_save_directory() -> PathBuf {
    // Get the path of the directory where save data is stored
}
```

As an exception, referentially transparent accessor methods (so-called getters or computed-property-like methods) do not start with a verb; name them after the value they return.

```rs
// Bad Example
impl Image {
    pub fn get_raw(&self) -> Vec<u8> {
        // Get the raw data of the image
    }
}

// Good Example
impl Image {
    pub fn raw(&self) -> Vec<u8> {
        // Get the raw data of the image
    }
}
```

## Avoid repeating words from the module name in function names

```rs
// Bad Example
mod slot_data {
    pub fn list_slot_indices() -> Vec<u32> {
         // ...
    }
}

// Good Example
mod slot_data {
    pub fn list_indices() -> Vec<u32> {
         // ...
    }
}
```

## Define constants, statics, and macros in the narrowest possible scope

If the module is a leaf module (the file contains no `mod`) and exposes only one item, define them at the top level; otherwise, define them in the narrowest possible scope.

## Put blank lines before and after `if`, `match`, `let else`, `for`, `while`, and `loop`

```rs
// Bad Example
fn foo(&mut self, a: Option<u32>) {
    let Some(a) = a else {
        return;
    };
    self.bar();
    self.baz(a);
    if self.qux(a) {
        self.quux();
    }
}

// Good Example
fn foo(&mut self, a: Option<u32>) {
    let Some(a) = a else {
        return;
    };

    self.bar();
    self.baz(a);

    if self.qux(a) {
        self.quux();
    }
}
```

## Do not break lines in the head expression of `match`, `for`, and `while`

```rs
// Bad Example
for (i, slot) in self
    .slots
    .iter()
    .enumerate()
    .skip(self.top)
    .take(PANEL_COUNT)
{
    // ...
}

// Good Example
let slots = self
    .slots
    .iter()
    .enumerate()
    .skip(self.top)
    .take(PANEL_COUNT);

for (i, slot) in slots {
    // ...
}
```

## Do not write five or more statements in an `if` block or a `match` arm

Reconsider the design, e.g. whether the statements can be moved outside or extracted into a function.

## Split files that exceed 200 lines

As an exception, do not split a file if splitting it would make the interaction between modules more convoluted (for example, if it would require a roundabout design such as having the caller invoke methods of the same object via return values).

Also, this rule never says "do not split files of 200 lines or fewer".

## Do not create `mod.rs`

Even if a file ends up containing only module declarations, accept that, and never use `mod.rs`.

## Do not create associated functions whose signature does not contain `Self`

```rs
// Bad Example
impl SlotData {
    pub fn list_indices() -> Vec<u32> {
        // ...
    }
}

// Good Example
pub fn list_indices() -> Vec<u32> {
    // ...
}
```

## Write dependents before their dependencies

```rs
// Bad Example
fn run() -> Result<(), String> {
    // ...
}

fn main() {
    if let Err(e) = run() {
        dialog::show_error_dialog(e.as_str());
    }
}

// Good Example
fn main() {
    if let Err(e) = run() {
        dialog::show_error_dialog(e.as_str());
    }
}

fn run() -> Result<(), String> {
    // ...
}
```

## Sort dependencies in lexicographic order

```toml
# Bad Example
[dependencies]
serde = { version = "1.0.229", features = ["derive"] }
rand = "0.10.4"

# Good Example
[dependencies]
rand = "0.10.4"
serde = { version = "1.0.229", features = ["derive"] }
```

## Do not split `use` declarations

```rs
// Bad Example
use std::sync::Arc;
use std::time::{Duration, Instant};

// Good Example
use std::{sync::Arc, time::{Duration, Instant}};
```

## Use a wildcard for four or more non-module imports at the same level

```rs
// Bad Example
use hoge::{Foo, Bar, Baz, Qux, fuga::Quux};

// Good Example
use hoge::{*, fuga::Quux};
```

## Call functions from other modules qualified with the module name

```rs
// Bad Example
use foo::{Hoge, some_function};

let bar = some_function();

// Good Example
use foo::{Hoge, self};

let bar = foo::some_function();
```

However, if the module name alone does not make clear what it is, qualify the path starting from a module name that does.

```rs
// Bad Example
use ron::de;

let data = de::from_bytes(&raw)?;

// Good Example
let data = ron::de::from_bytes(&raw)?;
```

## Make statically computable values constants whenever possible

```rs
// Bad Example
let top_y = SCREEN_SIZE.y / 2.0 - MARGIN - PANEL_SIZE.y / 2.0;

// Good Example
const TOP_Y: f32 = SCREEN_SIZE.y / 2.0 - MARGIN - PANEL_SIZE.y / 2.0;
```

## Do not derive without reason

Do not derive `Debug`, `Clone`, etc. with good intentions.
When deriving, there must always be a code path that uses it, or a concrete prospect of one.

## Put only one assertion in each test

```rs
// Bad Example
#[test]
fn test_hoge() {
    let mut state = new_state(6);

    state.foo();
    assert_eq!(state.bar, 5);

    let mut state = new_state(2);

    state.foo();
    assert_eq!(state.bar, 1);
}

// Good Example
#[test]
fn test_hoge_fuga() {
    let mut state = new_state(6);

    state.foo();
    assert_eq!(state.bar, 5);
}

#[test]
fn test_hoge_piyo() {
    let mut state = new_state(2);

    state.foo();
    assert_eq!(state.bar, 1);
}
```
