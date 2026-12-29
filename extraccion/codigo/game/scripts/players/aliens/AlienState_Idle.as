package players.aliens
{
   public class AlienState_Idle extends AlienState
   {
      
      public function AlienState_Idle(param1:Alien)
      {
         super(param1);
      }
      
      override public function Enter() : void
      {
         super.Enter();
         if(_alien.isAffectedByEnemyStateEffect())
         {
            _alien.view.gotoAndStop("idlePoison");
         }
         else
         {
            _alien.view.gotoAndStop("idle");
         }
      }
      
      override public function Update(param1:int) : void
      {
         super.Update(param1);
      }
   }
}

