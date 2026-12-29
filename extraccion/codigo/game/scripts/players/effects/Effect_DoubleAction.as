package players.effects
{
   import battle.Battle;
   
   public class Effect_DoubleAction extends Effect
   {
      
      public function Effect_DoubleAction(param1:Object, param2:int)
      {
         super(param1,param2);
      }
      
      override protected function InitializeEffect() : void
      {
         super.InitializeEffect();
         _chance = 100;
         _hits = 1;
         _target = TARGET_ME;
         _inmediateConsumption = true;
         _affectsAt = Battle.STATE_UPDATE_ITEM_EFFECTS;
         _isconsumedAt = Battle.STATE_UPDATE_ITEM_EFFECTS;
         _isAnnounceable = true;
      }
      
      override public function DoesEffect() : Boolean
      {
         return true;
      }
      
      override protected function Affect() : void
      {
         super.Affect();
         _battle.actionsLeft += 1;
      }
   }
}

