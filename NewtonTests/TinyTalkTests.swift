// TinyTalkTests.swift
// NewtonTests
//
// Tests for the TinyTalk lexer, parser, and interpreter.

import Testing
@testable import Newton

struct TinyTalkTests {

    // MARK: - Lexer

    @Test func lexerTokenizesNumbers() {
        var lexer = TinyTalkLexer(source: "42")
        let tokens = lexer.tokenize()
        #expect(tokens.count == 2) // number + eof
        if case .number(let n) = tokens[0].type {
            #expect(n == 42.0)
        } else {
            Issue.record("Expected number token")
        }
    }

    @Test func lexerTokenizesStrings() {
        var lexer = TinyTalkLexer(source: "\"hello world\"")
        let tokens = lexer.tokenize()
        if case .string(let s) = tokens[0].type {
            #expect(s == "hello world")
        } else {
            Issue.record("Expected string token")
        }
    }

    @Test func lexerTokenizesPipe() {
        var lexer = TinyTalkLexer(source: "|>")
        let tokens = lexer.tokenize()
        #expect(tokens[0].type == .pipe)
    }

    @Test func lexerTokenizesKeywords() {
        var lexer = TinyTalkLexer(source: "let goal ask")
        let tokens = lexer.tokenize()
        #expect(tokens[0].type == .keyword("let"))
        #expect(tokens[1].type == .keyword("goal"))
        #expect(tokens[2].type == .keyword("ask"))
    }

    @Test func lexerTokenizesIdentifiers() {
        var lexer = TinyTalkLexer(source: "myVariable another_var")
        let tokens = lexer.tokenize()
        #expect(tokens[0].type == .identifier("myVariable"))
        #expect(tokens[1].type == .identifier("another_var"))
    }

    @Test func lexerTokenizesComments() {
        var lexer = TinyTalkLexer(source: "// this is a comment")
        let tokens = lexer.tokenize()
        if case .comment(let text) = tokens[0].type {
            #expect(text == "this is a comment")
        } else {
            Issue.record("Expected comment token")
        }
    }

    @Test func lexerComplexExpression() {
        var lexer = TinyTalkLexer(source: "let data = [1, 2, 3] |> filter(x > 2)")
        let tokens = lexer.tokenize()
        // Should have: let, data, =, [, 1, ,, 2, ,, 3, ], |>, filter, (, x, >, 2, ), eof
        #expect(tokens.count > 10)
    }

    // MARK: - Parser

    @Test func parserLetBinding() throws {
        var lexer = TinyTalkLexer(source: "let x = 42")
        let tokens = lexer.tokenize()
        var parser = TinyTalkParser(tokens: tokens)
        let ast = try parser.parse()

        if case .program(let stmts) = ast,
           case .letBinding(let name, let value) = stmts.first {
            #expect(name == "x")
            if case .numberLiteral(let n) = value {
                #expect(n == 42.0)
            }
        } else {
            Issue.record("Expected let binding")
        }
    }

    @Test func parserArrayLiteral() throws {
        var lexer = TinyTalkLexer(source: "let nums = [1, 2, 3]")
        let tokens = lexer.tokenize()
        var parser = TinyTalkParser(tokens: tokens)
        let ast = try parser.parse()

        if case .program(let stmts) = ast,
           case .letBinding(_, let value) = stmts.first,
           case .arrayLiteral(let elements) = value {
            #expect(elements.count == 3)
        } else {
            Issue.record("Expected array literal")
        }
    }

    @Test func parserGoalDeclaration() throws {
        var lexer = TinyTalkLexer(source: "goal: \"Find the answer\"\nlet x = 42\ndone")
        let tokens = lexer.tokenize()
        var parser = TinyTalkParser(tokens: tokens)
        let ast = try parser.parse()

        if case .program(let stmts) = ast,
           case .goalDeclaration(let goal, let body) = stmts.first {
            #expect(goal == "Find the answer")
            #expect(!body.isEmpty)
        } else {
            Issue.record("Expected goal declaration")
        }
    }

    // MARK: - Interpreter

    @Test func interpreterSimpleAssignment() {
        var lexer = TinyTalkLexer(source: "let x = 42")
        let tokens = lexer.tokenize()
        var parser = TinyTalkParser(tokens: tokens)
        let ast = try! parser.parse()

        let interpreter = TinyTalkInterpreter()
        let output = interpreter.execute(ast)
        #expect(output.contains("42"))
    }

    @Test func interpreterArithmetic() {
        var lexer = TinyTalkLexer(source: "let result = sum([1, 2, 3, 4, 5])")
        let tokens = lexer.tokenize()
        var parser = TinyTalkParser(tokens: tokens)
        let ast = try! parser.parse()

        let interpreter = TinyTalkInterpreter()
        let output = interpreter.execute(ast)
        #expect(output.contains("15"))
    }

    @Test func interpreterGoalOutputs1eq1() {
        var lexer = TinyTalkLexer(source: "goal: \"Test goal\"\nlet x = 42\ndone")
        let tokens = lexer.tokenize()
        var parser = TinyTalkParser(tokens: tokens)
        let ast = try! parser.parse()

        let interpreter = TinyTalkInterpreter()
        let output = interpreter.execute(ast)
        #expect(output.contains("1==1"))
    }

    // MARK: - Transpiler

    @Test func pythonTranspilerLetBinding() {
        var lexer = TinyTalkLexer(source: "let x = 42")
        let tokens = lexer.tokenize()
        var parser = TinyTalkParser(tokens: tokens)
        let ast = try! parser.parse()

        let transpiler = PythonTranspiler()
        let python = transpiler.transpile(ast)
        #expect(python.contains("x = 42"))
        #expect(python.contains("import pandas"))
    }

    @Test func sqlTranspilerStepChain() {
        var lexer = TinyTalkLexer(source: "let result = load(\"sales.csv\")\n  |> filter(year > 2020)\n  |> take(10)")
        let tokens = lexer.tokenize()
        var parser = TinyTalkParser(tokens: tokens)
        let ast = try! parser.parse()

        let transpiler = SQLTranspiler()
        let sql = transpiler.transpile(ast)
        #expect(sql.contains("SELECT"))
        #expect(sql.contains("FROM"))
    }
}
