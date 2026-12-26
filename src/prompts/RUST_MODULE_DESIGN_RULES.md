---
name: rust-module-design-rules
description: Module design rules that must always be applied when writing or editing Rust code (*.rs).
paths:
  - "**/*.rs"
---

# Rust Module Design Rules

These rules must always be applied when creating, splitting, or editing Rust modules.

## Assumptions

- These rules cover all modules of a single crate.
- Every public symbol of every crate outside the scope may be used from any module inside the scope.
- In principle, one file means one module.
- Do not write `mod.rs`.
- These rules leave anything they do not constrain unrestricted; other rules still apply to it.

## Terms

- Root: The root module. The module that is not declared with `mod` by any module.
- Leaf: A leaf module. A module that contains no module declarations with `mod` at all.
- Parent: The parent module. The module reached by going one step from the module itself toward the root. The root has none.
- Children: The child modules. All modules reached by going one step from the module itself toward every leaf.
- Siblings: The sibling modules. All of the parent's children except the module itself. The root has none.
- Ancestors: The ancestor modules, including the module itself. All modules that appear when going from the module itself to the root.
- Lineage: The module itself and its descendant modules. All modules that appear when going from the module itself to every leaf.
- Use: A dependency. Referring to a symbol of a module different from the module itself, whether explicitly, implicitly, or indirectly. If a trait is implemented in module $M_d$ and the definitions of that implementation are used in module $M_r$, $M_r$ is regarded as using $M_d$. Let $M_m$ be a module in which a macro is defined; if that macro writes or generates a symbol defined in a module $M_s$ different from $M_m$, $M_m$ is regarded as using $M_s$.
- Public use: A re-export. Treating a used symbol as if it were defined in the module itself.
- Cyclic use: A cycle. For $n$ $(n ≥ 2)$ mutually different lineages $L_1, \cdots, L_n$, each $L_i$ uses $L_{i+1}$, where $L_{n+1}$ is $L_1$.
- LOC: Lines of code. The number of lines excluding blank lines, comments, doc comments, `use`, `mod`, and `extern crate`.

## Modules

- Basic Module: A module that satisfies all of the following:
  - It is not publicly used.
- Partial Module: A module that satisfies all of the following:
  - In principle, it is regarded as part of its parent when these rules are applied. Only the constraints below are applied to the partial module itself, with it as the point of reference.
  - It has no cyclic use with any partial module among its siblings.
  - All of its children are test modules.
  - It is publicly used by its parent.
  - It is not publicly used by anything other than its parent.
  - Except for uses from a lineage that is a test module, it is not used by specifying its module name from anywhere other than its parent.
  - It is not made public.
- Utility Module: A module that satisfies all of the following:
  - All of its children are utility modules or test modules.
  - It does not use any module except modules of external crates.
  - It is not publicly used.
- Test Module: A module that satisfies all of the following:
  - It is annotated with `#[cfg(test)]`.
  - If its parent is a partial module, "parent" means that partial module itself, not the module the partial module is regarded as part of.
  - If its ancestors include a utility module, it does not use any module other than external modules and the lineage of the first utility module that appears when going toward the root.
  - All of its children are test modules.
  - If it is the only test module among its siblings, it is written in the same file as its parent.
  - It is not publicly used.

## Rules

- The LOC of one module must be 200 lines or fewer.
- Every line of a module must be 100 characters or fewer.
- Every module must be at least one of the modules defined in Modules.
- For every module, and for each of its ancestors, there must be no cyclic use between the lineage of that ancestor and the lineages of that ancestor's siblings.
- Symbols defined in the crate must not be declared with `extern`.
- `impl` must not be written outside the lineage of the module in which its target is defined.
- `#[macro_export]` must not be used anywhere other than the following:
  - The root
  - The lineage of a utility module that is a child of the root
- `#[path]` must not be used for any file other than one that satisfies all of the following:
  - It is placed in the parent's directory.
  - It is a partial module.
  - It is not declared by any module other than its parent.
- Embedding Rust code with `include!`, procedural macros, or the like must not be done for any file other than one that satisfies all of the following:
  - It is placed under `OUT_DIR`.
  - It is automatically generated from files outside the crate.
  - It defines no modules.
  - It is not a module but a code fragment embedded at the location of the `include!`.

## Guides

This chapter states the intent of the rules.
Code that satisfies the wording of the rules but defeats the intent below is also a violation.

### Coding Style

The limits of 200 LOC per module and 100 characters per line exist to force modules to be split.
When a module exceeds 200 LOC, split it.
Never reduce LOC by removing line breaks or cramming code into fewer lines.

Format code with `rustfmt`.
Inside macros that `rustfmt` does not format, write the code by hand as `rustfmt` would format it.

```rs
// Bad Example
pub fn to_linear(c:Vec4)->Vec4{c.map(|c|if c<=0.04045{c/12.92}else{((c+0.055)/1.055).powf(2.4)})}

// Good Example
pub fn to_linear(c: Vec4) -> Vec4 {
    c.map(|c| {
        if c <= 0.04045 {
            c / 12.92
        } else {
            ((c + 0.055) / 1.055).powf(2.4)
        }
    })
}
```

### Integrator

A parent and its children may use each other, because a parent is the integrator of its children.
Define the following in the parent:

- The functions or objects that manage the lifetimes of the children and coordinate them to produce results
- The structs, enums, and other types shared among the children

```rs
// audio/decoder.rs
use super::Sound;

pub fn decode(data: &[u8]) -> Sound { /* ... */ }

// audio/mixer.rs
use super::Sound;

pub struct Mixer { /* ... */ }

impl Mixer {
    pub fn push(&mut self, sound: Sound) { /* ... */ }
}

// audio.rs
mod decoder;
mod mixer;

pub struct Sound {
    pub rate: u32,
    pub samples: Vec<f32>,
}

pub struct Audio {
    mixer: mixer::Mixer,
}

impl Audio {
    pub fn play(&mut self, data: &[u8]) {
        let sound = decoder::decode(data);
        self.mixer.push(sound);
    }
}
```

When the parent exceeds 200 LOC because of these definitions, move some of them into partial modules or utility modules.

### Layering

The constraints on cyclic use exist to separate concerns.
Arrange siblings in layers, as in a layered architecture, so that uses between them go in only one direction.
A module must use a lower layer as if it were an external library, and the lower layer must not know about the modules that use it.

For example, design a game as follows:

```rs
// main.rs

// Plugin system. Uses game and platform
mod plugin;
// Game logic. Uses platform
mod game;
// Mediation with the OS. Windows, audio, and so on
mod platform;

fn main() {
    // 1. Pass the game logic, with the plugin system hooked in, to the platform
    // 2. Callbacks go platform -> game logic -> plugin system
    // 3. Results return plugin system -> game logic -> platform
}
```

When a cyclic use between siblings seems necessary, resolve it as follows:

1. Define an intermediary type in the parent or in a utility module.
2. Make each sibling use the intermediary type instead of the other sibling.
3. Integrate the siblings in the parent, converting types where necessary.

Do not avoid this on the grounds that the type conversion or the similar type definitions violate the DRY principle; preventing the cyclic use takes priority.

### Granularity

Split modules by domain.
To determine the domain, identify what the code is for and what the code centers on, and put only code that shares the same answer into one module.
Do not group code merely because it performs the same kind of operation, and do not collect unrelated code in a module such as `util`.

The following bad example satisfies all the constraints in Rules, but it scatters the Ogg code across two modules and mixes it with the PNG code.

```rs
// Bad Example

// audio.rs
pub fn decode_ogg(data: &[u8]) -> (u16, u32, Vec<i16>) { /* ... */ }

// util.rs
pub mod audio;

pub fn decode_png(data: &[u8]) -> (u32, u32, Vec<u8>) { /* ... */ }
pub fn encode_png(w: u32, h: u32, data: &[u8]) -> Vec<u8> { /* ... */ }

pub fn encode_ogg(ch: u16, rate: u32, samples: &[i16]) -> Vec<u8> { /* ... */ }

// Good Example

// ogg.rs
pub fn decode(data: &[u8]) -> (u16, u32, Vec<i16>) { /* ... */ }
pub fn encode(ch: u16, rate: u32, samples: &[i16]) -> Vec<u8> { /* ... */ }

// png.rs
pub fn decode(data: &[u8]) -> (u32, u32, Vec<u8>) { /* ... */ }
pub fn encode(w: u32, h: u32, data: &[u8]) -> Vec<u8> { /* ... */ }
```

When a module exceeds 100 LOC, consider how it could be split, and ask the user whether to split it.
