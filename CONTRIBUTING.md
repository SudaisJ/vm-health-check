# Contributing to VM Health Check

Thank you for your interest in contributing to the VM Health Check project!

## How to Contribute

### Reporting Issues

If you find a bug or have a suggestion:

1. Check the existing issues to avoid duplicates
2. Open a new issue with a clear title and description
3. Include:
   - Your Linux distribution and version
   - Bash version
   - Steps to reproduce the issue
   - Expected vs actual behavior

### Submitting Pull Requests

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/your-feature`
3. Make your changes and test thoroughly
4. Commit with clear messages: `git commit -am 'Add feature'`
5. Push to the branch: `git push origin feature/your-feature`
6. Open a Pull Request with description of changes

### Development Guidelines

- Follow bash best practices and shellcheck recommendations
- Add comments for complex logic
- Test on multiple Linux distributions
- Update documentation for new features
- Maintain backward compatibility when possible

## Code Style

- Use 4 spaces for indentation
- Quote variables to prevent word splitting
- Add descriptive variable names
- Include comments for non-obvious code

## Testing

Before submitting:

```bash
# Run shellcheck for lint issues
shellcheck vm-health-check.sh

# Test on your system
./vm-health-check.sh
./vm-health-check.sh explain
./vm-health-check.sh --help
```

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

---

Thank you for helping improve VM Health Check!
