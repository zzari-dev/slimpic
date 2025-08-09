import 'dart:io';

/// 테스트 실행 스크립트
/// 
/// 사용법:
/// dart test_runner.dart [unit|integration|all]
void main(List<String> args) async {
  final testType = args.isNotEmpty ? args[0] : 'all';
  
  print('🧪 SlimPic 테스트 실행기');
  print('=' * 50);
  
  switch (testType) {
    case 'unit':
      await runUnitTests();
      break;
    case 'integration':
      await runIntegrationTests();
      break;
    case 'all':
    default:
      await runAllTests();
      break;
  }
}

Future<void> runUnitTests() async {
  print('📋 단위 테스트 실행 중...');
  
  final result = await Process.run(
    'flutter',
    ['test', 'test/unit/'],
    workingDirectory: '.',
  );
  
  print(result.stdout);
  if (result.stderr.isNotEmpty) {
    print('❌ 에러: ${result.stderr}');
  }
  
  if (result.exitCode == 0) {
    print('✅ 단위 테스트 완료');
  } else {
    print('❌ 단위 테스트 실패');
  }
}

Future<void> runIntegrationTests() async {
  print('🔗 통합 테스트 실행 중...');
  
  final result = await Process.run(
    'flutter',
    ['test', 'test/integration/'],
    workingDirectory: '.',
  );
  
  print(result.stdout);
  if (result.stderr.isNotEmpty) {
    print('❌에러: ${result.stderr}');
  }
  
  if (result.exitCode == 0) {
    print('✅ 통합 테스트 완료');
  } else {
    print('❌ 통합 테스트 실패');
  }
}

Future<void> runAllTests() async {
  print('🚀 전체 테스트 실행 중...');
  
  await runUnitTests();
  print('');
  await runIntegrationTests();
  
  print('');
  print('📊 테스트 커버리지 생성 중...');
  
  final coverageResult = await Process.run(
    'flutter',
    ['test', '--coverage'],
    workingDirectory: '.',
  );
  
  if (coverageResult.exitCode == 0) {
    print('✅ 커버리지 리포트 생성 완료: coverage/lcov.info');
  } else {
    print('❌ 커버리지 생성 실패');
  }
}