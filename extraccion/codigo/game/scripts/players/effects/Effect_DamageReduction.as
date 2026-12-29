package players.effects
{
   import battle.Battle;
   
   public class Effect_DamageReduction extends Effect
   {
      
      public function Effect_DamageReduction(param1:Object, param2:int)
      {
         super(param1,param2);
      }
      
      override protected function InitializeEffect() : void
      {
         super.InitializeEffect();
         _target = TARGET_ME;
         _inmediateConsumption = false;
         _affectsAt = Battle.STATE_UPDATE_EFFECTS_3;
         _isconsumedAt = Battle.STATE_UPDATE_EFFECTS_2;
      }
      
      override public function DoesEffect() : Boolean
      {
         return true;
      }
      
      override public function CalculateEffect() : void
      {
         _effectCalculatedPower = _power;
         _hits = 1;
      }
      
      override protected function Affect() : void
      {
         super.Affect();
         _alienTarget.damageReduction += _effectCalculatedPower;
      }
      
      override protected function Unaffect() : void
      {
         super.Unaffect();
         _alienTarget.damageReduction -= _effectCalculatedPower;
      }
   }
}

