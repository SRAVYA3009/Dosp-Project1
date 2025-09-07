import gleam/erlang/process
import gleam/int
import gleam/list
import gleam/otp/actor
import messages

pub type BossState {
  BossState(
    results: List(Int),
    active_workers: Int,
    worker_subjects: List(process.Subject(messages.WorkerMessage)),
  )
}

fn boss_behavior(
  state: BossState,
  msg: messages.BossMessage,
) -> actor.Next(BossState, messages.BossMessage) {
  case msg {
    messages.StartWork(n, k, work_unit_size, boss_subject) -> {
      let work_units = create_work_units(1, n, work_unit_size)
      assign_work_units(work_units, state.worker_subjects, k, boss_subject)
      let new_state =
        BossState(state.results, list.length(work_units), state.worker_subjects)
      actor.continue(new_state)
    }

    messages.WorkerResult(results) -> {
      let new_results = list.append(state.results, results)
      actor.continue(BossState(
        new_results,
        state.active_workers,
        state.worker_subjects,
      ))
    }

    messages.WorkerFinished -> {
      let remaining = state.active_workers - 1
      case remaining {
        0 -> {
          list.each(state.worker_subjects, fn(w) {
            process.send(w, messages.Stop)
          })
          actor.stop()
        }
        _ ->
          actor.continue(BossState(
            state.results,
            remaining,
            state.worker_subjects,
          ))
      }
    }

    messages.GetFinalResults(reply_to) -> {
      process.send(reply_to, list.sort(state.results, int.compare))
      actor.continue(state)
    }
  }
}

fn create_work_units(start: Int, end: Int, unit_size: Int) -> List(#(Int, Int)) {
  case start > end {
    True -> []
    False -> {
      let unit_end = int.min(start + unit_size - 1, end)
      [#(start, unit_end), ..create_work_units(unit_end + 1, end, unit_size)]
    }
  }
}

fn assign_work_units(
  units: List(#(Int, Int)),
  workers: List(process.Subject(messages.WorkerMessage)),
  k: Int,
  boss_subject: process.Subject(messages.BossMessage),
) -> Nil {
  case units {
    [] -> Nil
    [unit, ..rest_units] -> {
      let #(start, end) = unit
      case workers {
        [] -> Nil
        [w, ..rest_workers] -> {
          process.send(w, messages.WorkUnit(start, end, k, boss_subject))
          assign_work_units(
            rest_units,
            list.append(rest_workers, [w]),
            k,
            boss_subject,
          )
        }
      }
    }
  }
}

pub fn start_boss(
  worker_subjects: List(process.Subject(messages.WorkerMessage)),
) -> Result(process.Subject(messages.BossMessage), String) {
  let state = BossState([], 0, worker_subjects)
  case actor.new(state) |> actor.on_message(boss_behavior) |> actor.start() {
    Ok(started) -> Ok(started.data)
    Error(_) -> Error("Failed to start boss")
  }
}

pub fn start_boss_simple() -> Result(
  process.Subject(messages.BossMessage),
  String,
) {
  start_boss([])
}
