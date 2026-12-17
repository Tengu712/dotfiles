use std::{
    env,
    fs::File,
    io::{self, Write},
    process::{self, Command, Stdio},
};

fn main() {
    let args: Vec<String> = env::args().collect();
    if args.len() < 2 {
        eprintln!("usage: search (af|ag) [--out=tmp-filepath] [exclude-glob...]");
        process::exit(1);
    }

    let mut tmpfile = None;
    let mut exclude_args = Vec::with_capacity(args.len());

    for arg in &args[2..] {
        match arg.strip_prefix("--out=") {
            Some(v) => tmpfile = Some(v),
            None => exclude_args.push(format!("--glob=!{arg}")),
        }
    }

    match args[1].as_str() {
        "af" => af(&exclude_args, tmpfile),
        "ag" => ag(&exclude_args, tmpfile),
        v => {
            eprintln!("invalid argument: {v}");
            process::exit(1);
        }
    }
}

fn af(exclude_args: &[String], tmpfile: Option<&str>) {
    const RG_ARGS: &[&str] = &[
        "--files",
        "--hidden",
        "--follow",
        "--no-ignore",
        "--no-messages",
    ];
    const FZF_ARGS: &[&str] = &[
        "--preview",
        #[cfg(target_os = "macos")]
        "cat {}",
        #[cfg(target_os = "windows")]
        "type {}",
    ];

    let output = Command::new("rg")
        .args(RG_ARGS)
        .args(exclude_args)
        .stdin(Stdio::inherit())
        .stderr(Stdio::inherit())
        .stdout(Stdio::piped())
        .spawn()
        .unwrap();
    let output = Command::new("fzf")
        .args(FZF_ARGS)
        .stdin(Stdio::from(output.stdout.unwrap()))
        .stderr(Stdio::inherit())
        .stdout(Stdio::piped())
        .output()
        .unwrap();
    out(&output.stdout, tmpfile);
}

fn ag(exclude_args: &[String], tmpfile: Option<&str>) {
    const RG_ARGS: &[&str] = &[
        "--hidden",
        "--line-number",
        "--no-heading",
        "--no-messages",
        "--color=never",
    ];
    const FZF_ARGS: &[&str] = &[
        "--delimiter=:",
        "--with-nth=3..",
        "--preview",
        "rg-preview {1} {2}",
        "--preview-label",
        " ",
        "--preview-window",
        "right,border,+{2}/2",
        "--bind",
        "focus:transform-preview-label:echo {1}",
    ];

    let output = Command::new("rg")
        .args(RG_ARGS)
        .args(exclude_args)
        .arg("")
        .stdin(Stdio::inherit())
        .stderr(Stdio::inherit())
        .stdout(Stdio::piped())
        .spawn()
        .unwrap();
    let output = Command::new("fzf")
        .args(FZF_ARGS)
        .stdin(Stdio::from(output.stdout.unwrap()))
        .stderr(Stdio::inherit())
        .stdout(Stdio::piped())
        .output()
        .unwrap();
    out(&output.stdout, tmpfile);
}

fn out(stdout: &[u8], tmpfile: Option<&str>) {
    if let Some(tmpfile) = tmpfile {
        let Ok(mut tmpfile) = File::create(tmpfile) else {
            eprintln!("{} not exist or something is wrong", tmpfile);
            process::exit(1);
        };
        tmpfile.write_all(stdout).unwrap();
    } else {
        io::stdout().write_all(stdout).unwrap();
    }
}
