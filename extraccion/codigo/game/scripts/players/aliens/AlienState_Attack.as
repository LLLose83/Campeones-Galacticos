package players.aliens
{
   import flash.events.Event;
   import players.skills.Skill;
   
   public class AlienState_Attack extends AlienState
   {
      
      private var _state:int = 0;
      
      private var _time:int;
      
      public function AlienState_Attack(param1:Alien)
      {
         super(param1);
      }
      
      override public function Enter() : void
      {
         _alien.view.gotoAndStop("attack" + String(_alien.attackUsedNumber));
         _alien.view.addEventListener("attackEnd",this.onAttackEnd);
         _alien.view.parent.addChild(_alien.view);
         _alien.SearchSkillsByType(Skill.ATTACK)[_alien.attackUsedNumber - 1].PlaySound();
      }
      
      private function onAttackEnd(param1:Event) : void
      {
         _alien.view.removeEventListener("attackEnd",this.onAttackEnd);
         _alien.SetState(_alien.previousStateStr);
      }
      
      override public function Destroy() : void
      {
         if(_alien != null)
         {
            if(_alien.view != null)
            {
               _alien.view.removeEventListener("attackEnd",this.onAttackEnd);
            }
            _alien = null;
         }
      }
   }
}

