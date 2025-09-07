import gleam/erlang/process

pub type BossMessage {
  StartWork(
    n: Int,
    k: Int,
    work_unit_size: Int,
    boss_subject: process.Subject(BossMessage),
  )
  WorkerResult(results: List(Int))
  WorkerFinished
  GetFinalResults(reply_to: process.Subject(List(Int)))
}

pub type WorkerMessage {
  WorkUnit(start: Int, stop: Int, k: Int, boss: process.Subject(BossMessage))
  Stop
}
