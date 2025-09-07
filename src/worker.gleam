import gleam/erlang/process
import gleam/float
import gleam/int
import gleam/io
import gleam/list
import gleam/otp/actor
import messages

pub type WorkerState =
  Int

fn worker_behavior(
  worker_id: Int,
  message: messages.WorkerMessage,
) -> actor.Next(Int, messages.WorkerMessage) {
  case message {
    messages.WorkUnit(start, end, k, boss) -> {
      
      let results = find_solutions_in_range(start, end, k)
      process.send(boss, messages.WorkerResult(results))
      process.send(boss, messages.WorkerFinished)

      actor.continue(worker_id)
    }

    messages.Stop -> {
      actor.stop()
    }
  }
}

fn is_perfect_square(n: Int) -> Bool {
  case float.square_root(int.to_float(n)) {
    Ok(sqrt_val) -> {
      let rounded = float.truncate(sqrt_val)
      rounded * rounded == n
    }
    Error(_) -> False
  }
}

fn sum_of_consecutive_squares(start: Int, k: Int) -> Int {
  sum_range_helper(start, k, 0, 0)
}

fn sum_range_helper(start: Int, k: Int, i: Int, acc: Int) -> Int {
  case i >= k {
    True -> acc
    False -> {
      let current = start + i
      let new_acc = acc + current * current
      sum_range_helper(start, k, i + 1, new_acc)
    }
  }
}

fn check_sequence(start: Int, k: Int) -> Bool {
  let sum = sum_of_consecutive_squares(start, k)
  is_perfect_square(sum)
}


fn find_solutions_in_range(start: Int, end: Int, k: Int) -> List(Int) {
  find_solutions_helper(start, end, k, [])
}

fn find_solutions_helper(
  current: Int,
  end: Int,
  k: Int,
  acc: List(Int),
) -> List(Int) {
  case current > end {
    True -> list.reverse(acc)
    False -> {
      let new_acc = case check_sequence(current, k) {
        True -> {
          io.println(
            "Worker: Found solution starting at " <> int.to_string(current),
          )
          [current, ..acc]
        }
        False -> acc
      }
      find_solutions_helper(current + 1, end, k, new_acc)
    }
  }
}

pub fn start_worker(
  worker_id: Int,
) -> Result(process.Subject(messages.WorkerMessage), String) {
  case
    actor.new(worker_id)
    |> actor.on_message(worker_behavior)
    |> actor.start()
  {
    Ok(started) -> {
      
      Ok(started.data)
    }
    Error(_) -> Error("Failed to start worker " <> int.to_string(worker_id))
  }
}

pub fn start_workers(
  num_workers: Int,
) -> Result(List(process.Subject(messages.WorkerMessage)), String) {
  let worker_ids = list.range(1, num_workers)
  start_workers_helper(worker_ids, [])
}

fn start_workers_helper(
  worker_ids: List(Int),
  acc: List(process.Subject(messages.WorkerMessage)),
) -> Result(List(process.Subject(messages.WorkerMessage)), String) {
  case worker_ids {
    [] -> Ok(list.reverse(acc))
    [id, ..rest] -> {
      case start_worker(id) {
        Ok(subject) -> start_workers_helper(rest, [subject, ..acc])
        Error(msg) -> Error(msg)
      }
    }
  }
}

