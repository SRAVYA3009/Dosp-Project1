import argv
import boss
import gleam/erlang/atom
import gleam/erlang/process
import gleam/float
import gleam/int
import gleam/io
import messages
import worker

@external(erlang, "erlang", "statistics")
fn erlang_statistics(stat: atom.Atom) -> #(Int, Int)

fn print_efficiency() {
  let #(wall_ms, _) = erlang_statistics(atom.create("wall_clock"))
  let #(cpu_ms, _) = erlang_statistics(atom.create("runtime"))

  let safe_wall = case wall_ms {
    0 -> 1
    x -> x
  }
  let efficiency = int.to_float(cpu_ms) /. int.to_float(safe_wall)
  io.println("---- Efficiency Report ----")
  io.println("REALTIME (ms): " <> int.to_string(wall_ms))
  io.println("CPU_TIME (ms): " <> int.to_string(cpu_ms))
  io.println("EFFICIENCY (CPU/Wall): " <> float.to_string(efficiency))
  case efficiency >=. 4.0 {
    True -> io.println("🎯 EXCELLENT EFFICIENCY! (>=4x)")
    False ->
      case efficiency >=. 2.0 {
        True -> io.println("✓ Good efficiency (>=2x)")
        False -> io.println("⚠ Low efficiency (<2x)")
      }
  }
  io.println("---------------------------")
}

pub fn main() {
  let args = argv.load().arguments

  case args {
    [n_str, k_str] -> {
      case int.parse(n_str) {
        Ok(n) -> {
          case int.parse(k_str) {
            Ok(k) -> run_lukas(n, k)
            Error(_) -> io.println("Error: k must be an integer")
          }
        }
        Error(_) -> io.println("Error: N must be an integer")
      }
    }
    _ -> print_usage()
  }
  print_efficiency()
}

fn run_lukas(n: Int, k: Int) -> Nil {
  let num_workers = 4
  let work_unit_size = int.max(1, n / { num_workers * 20 })

  io.println(
    "Starting Lukas solver with N="
    <> int.to_string(n)
    <> ", k="
    <> int.to_string(k),
  )
  io.println(
    "Using "
    <> int.to_string(num_workers)
    <> " workers, work unit size "
    <> int.to_string(work_unit_size),
  )

  case worker.start_workers(num_workers) {
    Ok(worker_subjects) -> {
      case boss.start_boss(worker_subjects) {
        Ok(boss_subject) -> {
          process.send(
            boss_subject,
            messages.StartWork(n, k, work_unit_size, boss_subject),
          )

          wait_for_boss_completion()
        }
        Error(msg) -> io.println("Error starting boss: " <> msg)
      }
    }
    Error(msg) -> io.println("Error starting workers: " <> msg)
  }
}

fn wait_for_boss_completion() -> Nil {
  process.sleep(50)
}

fn print_usage() {
  io.println("Usage: lukas <N> <k>")
}
