## Contributing

Contributions are what make the open source community such an amazing place to learn, inspire, and create. Any
contributions you make are **greatly appreciated**.

If you have a suggestion that would make this better, please fork the repo and create a pull request. You can also open
an issue with the tag "enhancement".
Remember to give the project a star! Thanks again!

Follow the setup and renaming instructions in [the guide](GUIDE.md). Before opening a pull request, run the local validation suite:

```bash
just validate
```

This checks Clippy, formatting, unit tests, and a release build. Keep the tracked `Cargo.lock` current through Cargo when changing dependencies; CI runs Clippy, tests, and the release build with `--locked`.

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request
