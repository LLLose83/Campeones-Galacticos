package players.aliens
{
   public class AlienState_Defense extends AlienState
   {
      
      public function AlienState_Defense(param1:Alien)
      {
         super(param1);
      }
      
      override public function Enter() : void
      {
         _alien.view.gotoAndStop("defenseIdle");
      }
   }
}

