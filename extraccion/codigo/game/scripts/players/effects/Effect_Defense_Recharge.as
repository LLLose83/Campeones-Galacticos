package players.effects
{
   import battle.Battle;
   
   public class Effect_Defense_Recharge extends Effect
   {
      
      public function Effect_Defense_Recharge(param1:Object, param2:int)
      {
         super(param1,param2);
      }
      
      override protected function InitializeEffect() : void
      {
         super.InitializeEffect();
         _target = TARGET_ME;
         _inmediateConsumption = true;
         _affectsAt = Battle.STATE_UPDATE_EFFECTS_3;
         _isconsumedAt = Battle.STATE_UPDATE_EFFECTS_3;
         _hits = 1;
      }
      
      override public function DoesEffect() : Boolean
      {
         return true;
      }
      
      override public function CalculateEffect() : void
      {
         if(_source == SOURCE_ITEM)
         {
            _effectCalculatedPower = _alienTarget.mp * (_power / 100);
         }
         else
         {
            _effectCalculatedPower = _alienTarget.mp * (_power / 100);
         }
         if(_effectCalculatedPower <= 0)
         {
            _effectCalculatedPower = 1;
         }
      }
      
      override protected function Affect() : void
      {
         super.Affect();
         _alienTarget.currentMp += _effectCalculatedPower;
      }
   }
}

