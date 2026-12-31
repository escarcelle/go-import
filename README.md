# go-import

The pages of <https://go.escarcelle.dev>. They tell Go in which repository of [escarcelle](https://github.com/escarcelle) a module lies, so that `go get go.escarcelle.dev/jellyapi` works.

`modules.txt` lists every module that has a repository of its own. A merge into `dev` publishes the pages a minute later. The modules of `escarcelle/lib` need no line: every path that is not in the list leads there, as soon as the line `* lib` is in it.

To look at the pages before that, run `bash build.sh site`.

## Disclaimer

This project is built with care and follows security best practices, but it is intended for personal / self-hosted use. No guarantees of fitness for production environments. Use at your own risk.

This project was built with AI assistance. The human maintainer defines architecture, supervises implementation, and makes all final decisions.

## License

Apache-2.0. See [LICENSE](LICENSE).
