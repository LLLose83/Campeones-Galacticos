package players.effects
{
   import battle.Battle;
   
   public class Effect_HP_Regeneration extends Effect
   {
      
      public function Effect_HP_Regeneration(param1:Object, param2:int)
      {
         super(param1,param2);
      }
      
      override protected function InitializeEffect() : void
      {
         super.InitializeEffect();
         _target = TARGET_ME;
         _inmediateConsumption = false;
         _affectsAt = Battle.STATE_UPDATE_EFFECTS_1;
         _isconsumedAt = Battle.STATE_UPDATE_EFFECTS_1;
         _isStateEffect = true;
         _isAnnounceable = true;
      }
      
      override public function DoesEffect() : Boolean
      {
         if(!_alienTarget.SearchEffect(_id))
         {
            _chance = int(_effectData.chance);
            return Math.random() <= _chance / 100;
         }
         return false;
      }
      
      override public function CalculateEffect() : void
      {
         if(_source == SOURCE_ITEM)
         {
            _effectCalculatedPower = _alienTarget.hp * (_power / 100);
            _hits = _baseHits + 1;
         }
         else
         {
            _effectCalculatedPower = _alienTarget.hp * (_power / 100);
            _hits = _baseHits + int(_effectData.minturns) + Math.ceil(Math.random() * (int(_effectData.maxturns) - int(_effectData.minturns)));
         }
         if(_effectCalculatedPower <= 0)
         {
            _effectCalculatedPower = 1;
         }
      }
      
      override protected function Affect() : void
      {
         super.Affect();
         _alienTarget.currentHp += _effectCalculatedPower;
      }
      
      override protected function Unaffect() : void
      {
         super.Unaffect();
      }
      
      override public function CheckAffect(param1:String) : Boolean
      {
         if(_affectsAt == param1)
         {
            _affecting = true;
            this.Affect();
            return true;
         }
         return false;
      }
   }
}

