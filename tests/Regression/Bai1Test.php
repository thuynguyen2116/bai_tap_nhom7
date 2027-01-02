<?php

namespace Tests\Regression;

use App\Services\CreditLoadPolicy;
use App\Services\InstallmentCalculator;
use App\Services\InvoiceQuotationService;
use App\Services\PrerequisiteChecker;
use App\Services\RegistrationEligibilityService;
use App\Services\ScheduleConflictChecker;
use App\Services\TuitionCalculator;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use Tests\Support\Stubs\CourseResultProviderStub;


class Bai1Test extends TestCase
{
    private const EVIDENCE_DIR = __DIR__ . '/../../evidence/bai1';
    private const LOG = __DIR__ . '/../../evidence/bai1/ket_qua_bai1.csv';

    public static function setUpBeforeClass(): void
    {
        if (!is_dir(self::EVIDENCE_DIR) && !mkdir(self::EVIDENCE_DIR, 0777, true) && !is_dir(self::EVIDENCE_DIR)) {
            throw new \RuntimeException('Could not create the Bài 1 evidence directory.');
        }

        if (file_put_contents(self::LOG, "\xEF\xBB\xBFTC ID,Kết quả thực tế,Trạng thái\n") === false) {
            throw new \RuntimeException('Could not initialize the Bài 1 CSV evidence file.');
        }
    }

    private function kiemTra(mixed $expected, callable $call): void
    {
        try {
            $actual = $call();
        } catch (\Throwable $e) {
            $actual = (new \ReflectionClass($e))->getShortName();
        }

        $testId = $this->dataName();
        if (!preg_match('/^TC-[A-Z]+-\d+$/', $testId)) {
            throw new \RuntimeException('Invalid Bài 1 testcase ID for evidence: ' . $testId);
        }

        $status = $expected === $actual ? 'PASS' : 'FAIL';
        $actualJson = json_encode($actual, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
        $actualEvidenceJson = json_encode($actual, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_PRETTY_PRINT);
        $expectedJson = json_encode($expected, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_PRETTY_PRINT);
        if ($actualJson === false || $actualEvidenceJson === false || $expectedJson === false) {
            throw new \RuntimeException('Could not encode Bài 1 testcase results as JSON.');
        }

        $f = fopen(self::LOG, 'a');
        if ($f === false) {
            throw new \RuntimeException('Could not open the Bài 1 CSV evidence file.');
        }
        $csvResult = fputcsv($f, [$testId, $actualJson, $status], ',', '"', '');
        fclose($f);
        if ($csvResult === false) {
            throw new \RuntimeException('Could not append to the Bài 1 CSV evidence file.');
        }

        $evidencePath = self::EVIDENCE_DIR . '/' . $testId . '_' . $status . '.txt';
        $stalePath = self::EVIDENCE_DIR . '/' . $testId . '_' . ($status === 'PASS' ? 'FAIL' : 'PASS') . '.txt';
        if (is_file($stalePath) && !unlink($stalePath)) {
            throw new \RuntimeException('Could not remove stale evidence for ' . $testId . '.');
        }

        $evidenceLines = [
            'Test case: ' . $testId,
            'Status: ' . $status,
            'Run at: ' . date(DATE_ATOM),
            'Runner: PHPUnit (PHP ' . PHP_VERSION . ')',
            'Source: tests/Regression/Bai1Test.php',
            '',
            'Expected:',
            $expectedJson,
            '',
            'Actual:',
            $actualEvidenceJson,
            '',
            'Run-level evidence: evidence/bai1/junit.xml; evidence/bai1/phpunit_log.txt; evidence/bai1/ket_qua_bai1.csv',
        ];
        if ($status === 'FAIL') {
            $evidenceLines[] = 'Failure: PHPUnit assertSame assertion failed because expected and actual values differ.';
        }

        if (file_put_contents($evidencePath, implode(PHP_EOL, $evidenceLines) . PHP_EOL, LOCK_EX) === false) {
            throw new \RuntimeException('Could not write per-test evidence for ' . $testId . '.');
        }

        $this->assertSame($expected, $actual);
    }

    private static function lay(array $result, array $expected): array
    {
        $out = [];
        foreach (array_keys($expected) as $key) {
            $out[$key] = array_key_exists($key, $result) ? $result[$key] : '(thiếu khóa)';
        }

        return $out;
    }

    private static function lich(int $thu, string $batDau, string $ketThuc): array
    {
        return ['weekday' => $thu, 'start_time' => $batDau, 'end_time' => $ketThuc];
    }

    public static function tinChi(): array
    {
        $ok = fn (int $t) => ['allowed' => true, 'code' => null, 'total_credits' => $t];
        $sai = ['allowed' => false, 'code' => 'REG_CREDIT_INPUT'];
        $vuot = ['allowed' => false, 'code' => 'REG_CREDIT_LIMIT'];

        return [
            'TC-CL-002' => [0, 1, $ok(1)],
            'TC-CL-003' => [-1, 3, $sai],
            'TC-CL-004' => [12, 0, $sai],
            'TC-CL-005' => [12, -3, $sai],
            'TC-CL-008' => [26, 3, $ok(29)],
            'TC-CL-009' => [27, 3, $ok(30)],
            'TC-CL-011' => [28, 3, $vuot + ['total_credits' => 31]],
            'TC-CL-014' => [100, 50, $vuot + ['total_credits' => 150]],
            'TC-CL-015' => [12, 3, ['allowed' => true, 'code' => null, 'current_credits' => 12, 'requested_credits' => 3, 'total_credits' => 15, 'max_credits' => 30]],
            'TC-CL-001' => [12, 3, $ok(15)],
            'TC-CL-006' => [-1, 0, $sai],
            'TC-CL-007' => [35, -1, $sai],
            'TC-CL-010' => [0, 30, $ok(30)],
            'TC-CL-012' => [30, 1, $vuot],
            'TC-CL-013' => [0, 31, $vuot],
            'TC-CL-016' => [28, 5, $vuot + ['current_credits' => 28, 'requested_credits' => 5, 'total_credits' => 33, 'max_credits' => 30]],
        ];
    }

    #[DataProvider('tinChi')]
    public function test_tin_chi(int $current, int $requested, array $expected): void
    {
        $this->kiemTra($expected, fn () => self::lay((new CreditLoadPolicy)->evaluate($current, $requested), $expected));
    }

    public static function trungLich(): array
    {
        $cu = [self::lich(2, '08:00', '10:00')];
        $t2 = fn (string $a, string $b) => self::lich(2, $a, $b);
        $loi = 'InvalidArgumentException';

        return [
            'TC-SC-001' => [[], $t2('08:00', '10:00'), false],
            'TC-SC-002' => [$cu, self::lich(3, '08:00', '10:00'), false],
            'TC-SC-003' => [$cu, $t2('13:00', '15:00'), false],
            'TC-SC-005' => [$cu, $t2('10:00', '12:00'), false],
            'TC-SC-006' => [$cu, $t2('06:00', '08:00'), false],
            'TC-SC-007' => [$cu, $t2('09:59', '12:00'), true],
            'TC-SC-011' => [$cu, $t2('07:00', '09:00'), true],
            'TC-SC-012' => [$cu, $t2('08:30', '09:30'), true],
            'TC-SC-014' => [$cu, $t2('08:00', '10:00'), true],
            'TC-SC-016' => [[$t2('08:00', '10:00'), self::lich(4, '13:00', '15:00')], self::lich(4, '14:00', '16:00'), true],
            'TC-SC-018' => [[$t2('08:00:00', '10:00:00')], $t2('09:00:00', '11:00:00'), true],
            'TC-SC-020' => [[$t2('08:00:00', '10:00:01')], $t2('10:00', '12:00'), true],
            'TC-SC-021' => [$cu, $t2('09:00', '09:00'), $loi],
            'TC-SC-022' => [$cu, $t2('11:00', '09:00'), $loi],
            'TC-SC-026' => [$cu, $t2('8h', '10:00'), $loi],
            'TC-SC-004' => [$cu, $t2('06:00', '07:00'), false],
            'TC-SC-008' => [$cu, $t2('06:00', '08:01'), true],
            'TC-SC-009' => [$cu, $t2('10:01', '12:00'), false],
            'TC-SC-010' => [$cu, $t2('09:00', '11:00'), true],
            'TC-SC-013' => [$cu, $t2('07:00', '11:00'), true],
            'TC-SC-015' => [$cu, $t2('08:00', '09:00'), true],
            'TC-SC-017' => [[$t2('08:00', '10:00'), $t2('13:00', '15:00')], $t2('10:00', '13:00'), false],
            'TC-SC-019' => [$cu, $t2('10:00:00', '12:00:00'), false],
            'TC-SC-023' => [$cu, $t2('10:00', '10:01'), false],
            'TC-SC-024' => [$cu, $t2('25:00', '26:00'), $loi],
            'TC-SC-025' => [$cu, $t2('08:60', '10:00'), $loi],
            'TC-SC-027' => [$cu, $t2('', '10:00'), $loi],
            'TC-SC-028' => [[$t2('10:00', '08:00')], $t2('13:00', '15:00'), $loi],
        ];
    }

    #[DataProvider('trungLich')]
    public function test_trung_lich(array $registered, array $new, mixed $expected): void
    {
        $this->kiemTra($expected, fn () => (new ScheduleConflictChecker)->hasConflict($registered, $new));
    }

    public static function tienQuyet(): array
    {
        return [
            'TC-PR-002' => [[1, 2], [5, 2, 1], []],
            'TC-PR-003' => [[1, 2, 3], [1, 3], [2]],
            'TC-PR-005' => [[1, 2], [], [1, 2]],
            'TC-PR-008' => [[], [], []],
            'TC-PR-009' => [[2, 2, 3, 3], [], [2, 3]],
            'TC-PR-010' => [[1, 1], [1], []],
            'TC-PR-001' => [[1, 2], [1, 2], []],
            'TC-PR-004' => [[1, 2, 3], [1], [2, 3]],
            'TC-PR-006' => [[1], [2], [1]],
            'TC-PR-007' => [[], [1, 2], []],
            'TC-PR-011' => [[1, 2], [1, 1], [2]],
        ];
    }

    #[DataProvider('tienQuyet')]
    public function test_tien_quyet(array $required, array $passed, array $missing): void
    {
        $this->kiemTra(['missing' => $missing, 'isSatisfied' => $missing === []], function () use ($required, $passed) {
            $checker = new PrerequisiteChecker;
            $thieu = array_values($checker->missingCourseIds($required, $passed));
            sort($thieu);

            return ['missing' => $thieu, 'isSatisfied' => $checker->isSatisfied($required, $passed)];
        });
    }

    public static function hocPhi(): array
    {
        return [
            'TC-TU-001' => [15, 0, 6_750_000, 0, 6_750_000],
            'TC-TU-002' => [0, 0, 0, 0, 0],
            'TC-TU-003' => [1, 0, 450_000, 0, 450_000],
            'TC-TU-005' => [15, 1_000_000, 6_750_000, 1_000_000, 5_750_000],
            'TC-TU-006' => [15, 1, 6_750_000, 1, 6_749_999],
            'TC-TU-007' => [15, 123_457, 6_750_000, 123_457, 6_626_543],
            'TC-TU-009' => [2, 900_000, 900_000, 900_000, 0],
            'TC-TU-010' => [2, 900_001, 900_000, 900_001, 0],
            'TC-TU-011' => [1, 100_000_000, 450_000, 100_000_000, 0],
            'TC-TU-013' => [-1, 0, 0, 0, 0],
            'TC-TU-014' => [10, -1, 4_500_000, 0, 4_500_000],
            'TC-TU-015' => [-5, -100_000, 0, 0, 0],
            'TC-TU-004' => [30, 0, 13_500_000, 0, 13_500_000],
            'TC-TU-008' => [2, 899_999, 900_000, 899_999, 1],
            'TC-TU-012' => [0, 500_000, 0, 500_000, 0],
            'TC-TU-016' => [-2, 100_000, 0, 100_000, 0],
            'TC-TU-017' => [3, 50_000, 1_350_000, 50_000, 1_300_000],
            'TC-TU-018' => [3, null, 1_350_000, 0, 1_350_000],
        ];
    }

    #[DataProvider('hocPhi')]
    public function test_hoc_phi(int $credits, ?int $balance, int $base, int $applied, int $total): void
    {
        $expected = ['base' => $base, 'creditBalance' => $applied, 'total' => $total];
        $this->kiemTra($expected, fn () => self::lay($balance === null
            ? (new TuitionCalculator)->calculate($credits)
            : (new TuitionCalculator)->calculate($credits, $balance), $expected));
    }

    public static function traGop(): array
    {
        $loi = 'InvalidArgumentException';

        return [
            'TC-IN-001' => [1_350_000, 1, [1_350_000]],
            'TC-IN-002' => [900_000, 3, [300_000, 300_000, 300_000]],
            'TC-IN-003' => [1_200_000, 12, array_fill(0, 12, 100_000)],
            'TC-IN-005' => [100, 3, [34, 33, 33]],
            'TC-IN-007' => [1_000_007, 12, [...array_fill(0, 11, 83_334), 83_333]],
            'TC-IN-009' => [0, 1, [0]],
            'TC-IN-010' => [0, 12, array_fill(0, 12, 0)],
            'TC-IN-012' => [1000, 0, $loi],
            'TC-IN-013' => [1000, 13, $loi],
            'TC-IN-015' => [-1, 3, $loi],
            'TC-IN-004' => [100, 2, [50, 50]],
            'TC-IN-006' => [11, 12, [...array_fill(0, 11, 1), 0]],
            'TC-IN-008' => [2, 5, [1, 1, 0, 0, 0]],
            'TC-IN-011' => [1, 2, [1, 0]],
            'TC-IN-014' => [1000, -1, $loi],
            'TC-IN-016' => [-1, 0, $loi],
        ];
    }

    #[DataProvider('traGop')]
    public function test_tra_gop(int $total, int $parts, mixed $expected): void
    {
        $this->kiemTra($expected, fn () => (new InstallmentCalculator)->split($total, $parts));
    }

    public static function dangKy(): array
    {
        $trung = self::lich(2, '09:00', '11:00');
        $khong = self::lich(3, '08:00', '10:00');
        $tuChoi = fn (string $code) => ['allowed' => false, 'code' => $code];

        return [
            'TC-EL-001' => [12, $khong, [1], [1], ['allowed' => true, 'code' => null, 'total_credits' => 15]],
            'TC-EL-002' => [27, $khong, [], [], ['allowed' => true, 'code' => null, 'total_credits' => 30]],
            'TC-EL-003' => [12, $khong, [1, 2], [1], $tuChoi('REG_PREREQUISITE')],
            'TC-EL-005' => [12, $trung, [1], [], $tuChoi('REG_SCHEDULE_CONFLICT')],
            'TC-EL-008' => [28, $trung, [], [], $tuChoi('REG_CREDIT_LIMIT')],
            'TC-EL-010' => [-1, $trung, [1], [], $tuChoi('REG_CREDIT_INPUT')],
            'TC-EL-004' => [12, $trung, [], [], $tuChoi('REG_SCHEDULE_CONFLICT')],
            'TC-EL-006' => [28, $khong, [], [], $tuChoi('REG_CREDIT_LIMIT')],
            'TC-EL-007' => [28, $khong, [1], [], $tuChoi('REG_CREDIT_LIMIT')],
            'TC-EL-009' => [28, $trung, [1], [], $tuChoi('REG_CREDIT_LIMIT')],
            'TC-EL-013' => [12, $khong, null, [], ['allowed' => true, 'code' => null, 'total_credits' => 15]],
        ];
    }

    private static function danhGia(int $current, array $candidate, ?array $required, array $passed): array
    {
        $service = new RegistrationEligibilityService(
            new CreditLoadPolicy,
            new ScheduleConflictChecker,
            new PrerequisiteChecker,
            new CourseResultProviderStub($passed),
        );

        return $service->evaluate(1, $current, 3, [self::lich(2, '08:00', '10:00')], $candidate, ...($required === null ? [] : [$required]));
    }

    #[DataProvider('dangKy')]
    public function test_dang_ky(int $current, array $candidate, ?array $required, array $passed, array $expected): void
    {
        $this->kiemTra($expected, function () use ($current, $candidate, $required, $passed, $expected) {
            $r = self::danhGia($current, $candidate, $required, $passed);
            if (isset($r['details']['total_credits'])) {
                $r['total_credits'] = $r['details']['total_credits'];
            }

            return self::lay($r, $expected);
        });
    }

    public static function baoGia(): array
    {
        return [
            'TC-QU-002' => [[15], 6_750_000, 0, 6_750_000, [6_750_000]],
            'TC-QU-003' => [[3, 100_000, 7], 1_350_000, 100_000, 1_250_000, [178_572, 178_572, 178_572, 178_571, 178_571, 178_571, 178_571]],
            'TC-QU-004' => [[0, 0, 1], 0, 0, 0, [0]],
            'TC-QU-008' => [[2, 2_000_000, 5], 900_000, 2_000_000, 0, [0, 0, 0, 0, 0]],
            'TC-QU-009' => [[30, 1, 12], 13_500_000, 1, 13_499_999, [...array_fill(0, 11, 1_125_000), 1_124_999]],
            'TC-QU-001' => [[15, 0, 3], 6_750_000, 0, 6_750_000, [2_250_000, 2_250_000, 2_250_000]],
            'TC-QU-005' => [[0, 500_000, 12], 0, 500_000, 0, array_fill(0, 12, 0)],
            'TC-QU-006' => [[1, 1, 12], 450_000, 1, 449_999, [...array_fill(0, 11, 37_500), 37_499]],
            'TC-QU-007' => [[4, 1_800_000, 4], 1_800_000, 1_800_000, 0, [0, 0, 0, 0]],
            'TC-QU-010' => [[-3, -5, 2], 0, 0, 0, [0, 0]],
        ];
    }

    #[DataProvider('baoGia')]
    public function test_bao_gia(array $args, int $base, int $balance, int $total, array $installments): void
    {
        $expected = ['base' => $base, 'creditBalance' => $balance, 'total' => $total, 'installments' => $installments];
        $this->kiemTra($expected, fn () => self::lay(
            (new InvoiceQuotationService(new TuitionCalculator, new InstallmentCalculator))->quote(...$args),
            $expected,
        ));
    }

    public static function cauTrucDauRa(): array
    {
        return [
            'TC-EL-011' => [[1], ['du_4_khoa' => true]],
            'TC-EL-012' => [[], ['du_4_khoa' => true, 'code' => 'REG_PREREQUISITE', 'co_message' => true]],
        ];
    }

    #[DataProvider('cauTrucDauRa')]
    public function test_cau_truc_dau_ra(array $passed, array $expected): void
    {
        $this->kiemTra($expected, function () use ($passed, $expected) {
            $r = self::danhGia(12, self::lich(3, '08:00', '10:00'), [1], $passed);
            $thieu = array_diff(['allowed', 'code', 'message', 'details'], array_keys($r));
            $actual = ['du_4_khoa' => $thieu === []];
            if (isset($expected['code'])) {
                $actual['code'] = $r['code'] ?? null;
                $actual['co_message'] = trim((string) ($r['message'] ?? '')) !== '';
                // Đọc message trong log để xác nhận nêu đúng nguyên nhân
                fwrite(STDOUT, PHP_EOL . 'TC-EL-012 message: ' . ($r['message'] ?? '(không có)') . PHP_EOL);
            }

            return $actual;
        });
    }

    public function test_tich_hop_module_that(): void
    {
        $f = fopen(self::LOG, 'a');
        fputcsv($f, ['TC-EL-014', 'Chưa có module kết quả học tập thật', 'BLOCKED'], ',', '"', '');
        fclose($f);
        $this->markTestSkipped('TC-EL-014: chờ module CourseResultProvider thật.');
    }

    public static function baoGiaLoi(): array
    {
        return [
            'TC-QU-011' => [0],
            'TC-QU-012' => [13],
        ];
    }

    #[DataProvider('baoGiaLoi')]
    public function test_bao_gia_so_dot_sai(int $parts): void
    {
        $this->kiemTra('InvalidArgumentException', fn () => (new InvoiceQuotationService(new TuitionCalculator, new InstallmentCalculator))->quote(3, 0, $parts));
    }
}
