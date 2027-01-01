# go-import

The pages of <https://go.escarcelle.dev>. They tell Go in which repository of [escarcelle](https://github.com/escarcelle) a module lies, so that `go get go.escarcelle.dev/jellyapi` works.

`modules.txt` lists every module with its repository, and with its folder there when it is not at the top. The line `move-canary-part move-canary-lib part` says that `go.escarcelle.dev/move-canary-part` lies in the folder `part` of `escarcelle/move-canary-lib`, where its tags begin with that folder: `part/v1.0.0`. Go knows such a folder since 1.25. A merge into `dev` publishes the pages a minute later, and every path that is not in the list is answered with 404.

To look at the pages before that, run `bash build.sh site`.

## Disclaimer

This project is built with care and follows security best practices, but it is intended for personal / self-hosted use. No guarantees of fitness for production environments. Use at your own risk.

This project was built with AI assistance. The human maintainer defines architecture, supervises implementation, and makes all final decisions.

## License

Apache-2.0. See [LICENSE](LICENSE).
