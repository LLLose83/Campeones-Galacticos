package players.aliens
{
   import flash.events.Event;
   
   public class AlienState_Hit extends AlienState
   {
      
      public function AlienState_Hit(param1:Alien)
      {
         super(param1);
      }
      
      override public function Enter() : void
      {
         if(_alien.view.currentLabel == "defenseIdle")
         {
            Sfx.PlaySound("AttackHitDefense");
            _alien.view.gotoAndStop("defend");
            _alien.view.addEventListener("hitEnd",this.onHitEnded);
         }
         else
         {
            Sfx.PlaySound("AttackHit");
            _alien.PlayHitSound();
            _alien.view.gotoAndStop("hitted");
            _alien.view.addEventListener("hitEnd",this.onHitEnded);
         }
      }
      
      private function onHitEnded(param1:Event) : void
      {
         _alien.view.removeEventListener("hitEnd",this.onHitEnded);
         this.CheckHP();
      }
      
      private function CheckHP() : void
      {
         if(_alien.currentHp <= 0)
         {
            _alien.SetState(Alien.ST_DEFEATED);
         }
         else
         {
            _alien.SetState(_alien.previousStateStr);
         }
      }
      
      override public function Destroy() : void
      {
         if(_alien != null)
         {
            if(_alien.view != null)
            {
               _alien.view.removeEventListener("hitEnd",this.onHitEnded);
            }
            _alien = null;
         }
      }
   }
}

