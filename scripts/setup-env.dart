import 'dart:io';

void main() {
  // .env 파일 읽기
  final envFile = File('.env');
  if (!envFile.existsSync()) {
    print('Error: .env file not found');
    exit(1);
  }

  final envVars = <String, String>{};
  final lines = envFile.readAsLinesSync();
  
  for (final line in lines) {
    if (line.trim().isEmpty || line.startsWith('#')) continue;
    final parts = line.split('=');
    if (parts.length == 2) {
      envVars[parts[0].trim()] = parts[1].trim();
    }
  }

  // google-services.json 템플릿 읽기
  final templateFile = File('android/app/google-services.json');
  if (!templateFile.existsSync()) {
    print('Error: google-services.json template not found');
    exit(1);
  }

  var content = templateFile.readAsStringSync();
  
  // 환경변수 치환
  envVars.forEach((key, value) {
    content = content.replaceAll('\${$key}', value);
  });

  // 결과 파일 생성
  final outputFile = File('android/app/google-services-generated.json');
  outputFile.writeAsStringSync(content);
  
  print('✅ google-services-generated.json created successfully');
}